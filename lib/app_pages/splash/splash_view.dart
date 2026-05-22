import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/app_enums.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

import '../../config/preferences_manager.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key, this.skipAuthCheck = false});

  /// When true, render the splash UI without running the auth check / auto
  /// navigation. Used as a placeholder while a deep link is being verified,
  /// so the splash auth flow doesn't race against [DeepLinkListener].
  final bool skipAuthCheck;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    if (!widget.skipAuthCheck) {
      _checkAuthAndNavigate();
    }
  }

  Future<void> _checkAuthAndNavigate() async {
    await Future.delayed(const Duration(seconds: 4));
    String? token = PreferencesManager.getAccessToken();
    if (!mounted) return;
    if (token != null && token.isNotEmpty) {
      NavigationService.navigateToAndRemoveAll(
        AppRoutes.bottomNavigationBarView,
      );

      ///commented for now since no way to logout out of resume job board
      //UserRole userRole = UserRole.fromString(
      //         PreferencesManager.getString("userRole") ?? UserRole.tenant.name,
      //       );
      // NavigationService.navigateToAndRemoveAll(
      //   userRole == UserRole.realtor
      //       ? AppRoutes.resumeJobBoard
      //       : AppRoutes.bottomNavigationBarView,
      // );
    } else {
      loginOpeningPage == LoginOpeningPage.normal;
      NavigationService.navigateToReplacement(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF85AFFF), Color(0xFF155CC8)],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.asset(
                ImagePath.logoIcon,
                height: 156,
                width: 156,
                fit: BoxFit.contain,
                colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
