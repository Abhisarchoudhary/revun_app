import 'dart:async';
import 'dart:convert';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app_pages/auth/cubit/auth_cubit.dart';
import '../routes/app_pages.dart';
import '../utils/navigation.dart';

/// Listens for `revun://magic-link?token=...` deep links and triggers
/// magic-link verification through [AuthCubit].
class DeepLinkListener extends StatefulWidget {
  const DeepLinkListener({super.key, required this.child});

  final Widget child;

  @override
  State<DeepLinkListener> createState() => _DeepLinkListenerState();
}

class _DeepLinkListenerState extends State<DeepLinkListener> {
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _sub;
  bool _handledInitial = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initDeepLinks());
  }

  Future<void> _initDeepLinks() async {
    if (!_handledInitial) {
      _handledInitial = true;
      try {
        final initial = await _appLinks.getInitialLink();
        if (initial != null) _handleUri(initial);
      } catch (e) {
        debugPrint('DeepLink initial error: $e');
      }
    }

    _sub = _appLinks.uriLinkStream.listen(
      _handleUri,
      onError: (Object err) => debugPrint('DeepLink stream error: $err'),
    );
  }

  static const _appLinkHost = 'apis.royalyorkpropertymanagement.ca';
  static const _magicVerifyPath = '/auth/magic-verify';

  void _handleUri(Uri uri) {
    debugPrint('DeepLink received: $uri');

    final isCustomScheme = uri.scheme == 'revun' && uri.host == 'magic-verify';
    final isAppLink = (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host == _appLinkHost &&
        uri.path.startsWith(_magicVerifyPath);

    if (!isCustomScheme && !isAppLink) return;

    final token = uri.queryParameters['token'];
    if (token == null || token.isEmpty) return;

    _verifyMagicLink(token);
  }

  Future<void> _verifyMagicLink(String token) async {
    final ctx = NavigationService.navigatorKey.currentContext;
    if (ctx == null) return;

    final response = await ctx.read<AuthCubit>().magicLinkVerifyApiCall(token);

    if (response?.status == true) {
      if (response?.data?.isOnBoardingCompleted == true) {
        NavigationService.navigateToAndRemoveAll(
          AppRoutes.bottomNavigationBarView,
        );
      } else {
        NavigationService.navigateTo(AppRoutes.signUpView);
      }
      return;
    }

    final email = _extractEmailFromJwt(token) ?? '';
    if (email.isNotEmpty) {
      ctx.read<AuthCubit>().onEmailChanged(email);
    }
    NavigationService.navigateTo(
      AppRoutes.checkYourEmail,
      arguments: {'email': email, 'showExpired': true},
    );
  }

  String? _extractEmailFromJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final payload = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(payload));
      final json = jsonDecode(decoded) as Map<String, dynamic>;
      return json['email'] as String?;
    } catch (e) {
      debugPrint('JWT decode error: $e');
      return null;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
