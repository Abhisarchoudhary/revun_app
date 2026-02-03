import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_enums.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

import '../../config/preferences_manager.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    await Future.delayed(const Duration(seconds: 4));
    String? token = PreferencesManager.getAccessToken();
    if (!mounted) return;
    if (token != null && token.isNotEmpty) {
      // NavigationService.navigateToAndRemoveAll(AppRoutes.inviteTenantView);
      NavigationService.navigateToAndRemoveAll(
        AppRoutes.bottomNavigationBarView,
      );
    } else {
      loginOpeningPage == LoginOpeningPage.normal;
      if(kDebugMode) {
        NavigationService.navigateToReplacement(AppRoutes.loginView);
      } else {
        NavigationService.navigateToReplacement(AppRoutes.loginView);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        color: AppColors.primaryColor,
        child: SafeArea(
          child: Column(
            // mainAxisAlignment: MainAxisAlignment.center,
            // crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 185),
              Image.asset(ImagePath.splashImage, height: 186, width: 155),
              const SizedBox(height: 32),
              Text(
                "RYPM",
                style: TextStyle(
                  color: AppColors.textWhiteColor,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
