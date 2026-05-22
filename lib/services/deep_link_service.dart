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

  final Set<String> _processedTokens = <String>{};
  String? _inFlightToken;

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

    // app_links can deliver the same URI via both getInitialLink() and the
    // stream on cold launch. Magic-link tokens are single-use, so the second
    // call would fail with "invalid/expired" and overwrite the first call's
    // successful navigation. Dedupe per token to prevent that.
    if (_inFlightToken == token || _processedTokens.contains(token)) {
      debugPrint('DeepLink token already processed, skipping duplicate');
      return;
    }
    _inFlightToken = token;

    _verifyMagicLink(token);
  }

  Future<void> _verifyMagicLink(String token) async {
    final ctx = await _waitForContext();
    if (ctx == null) {
      _inFlightToken = null;
      return;
    }

    try {
      final cubit = ctx.read<AuthCubit>();
      final response = await cubit.magicLinkVerifyApiCall(token);

      // Single-use token: never retry, regardless of outcome.
      _processedTokens.add(token);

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
        cubit.onEmailChanged(email);
      }
      NavigationService.navigateTo(
        AppRoutes.checkYourEmail,
        arguments: {'email': email, 'showExpired': true},
      );
    } finally {
      _inFlightToken = null;
    }
  }

  /// On cold launch the deep link can arrive before [MaterialApp] mounts its
  /// navigator. Poll briefly for the navigator context so the verify call
  /// isn't dropped silently.
  Future<BuildContext?> _waitForContext() async {
    for (var i = 0; i < 20; i++) {
      final ctx = NavigationService.navigatorKey.currentContext;
      if (ctx != null) return ctx;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    return NavigationService.navigatorKey.currentContext;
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
