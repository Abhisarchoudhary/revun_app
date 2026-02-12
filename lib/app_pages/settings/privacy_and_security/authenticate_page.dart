import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({super.key});

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen> {
  // State to manage password visibility
  bool _isPasswordVisible = false;

  // Controller to handle text input
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Export data"),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(left: 16.0, top: 30.h, right: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header
              Text(
                'Authentication',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              16.verticalSpace,

              // 2. Rich Text Description (Grey text + Bold Email)
              RichText(
                text: TextSpan(
                  style: AppTextStyleSU.regular16(
                    AppColors.subTextColor2,
                  ).copyWith(height: 1.3),
                  children: [
                    const TextSpan(
                      text:
                          'For security, we need you to confirm your password. Once the archive is ready, a secure download link will be sent to:\n',
                    ),
                    TextSpan(
                      text: 'johnd@gmail.com',
                      style: AppTextStyleSU.regular16(
                        AppColors.subTextColor2,
                      ).copyWith(
                        height: 1.3,
                        fontWeight: FontWeight.w700, // Bold for email
                        color:
                            AppColors
                                .subTextColor2, // Keep same color, just bold
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // 3. Password Label
              Text(
                'Enter password',
                style: AppTextStyleSU.regular16(AppColors.subTextColor2),
              ),
              const SizedBox(height: 8),

              // 4. Password TextField (iOS Style)
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  // Optional: Add shadow if needed to match iOS style exactly,
                  // but flat border matches the image better.
                ),
                child: TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible, // Toggle logic
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.primaryColor,
                    letterSpacing: 2.0, // Wider spacing for password dots
                  ),
                  decoration: InputDecoration(
                    hintText: '•••••••••',
                    hintStyle: TextStyle(
                      color: AppColors.subTextColor2.withOpacity(0.5),
                      letterSpacing: 2.0,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 16,
                    ),
                    // Border settings
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.backButtonBorderColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.primaryColor,
                      ),
                    ),
                    // Eye Icon
                    suffixIcon: IconButton(
                      icon: Icon(
                        // Switch icon based on state
                        _isPasswordVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.subTextColor2,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                ),
              ),

              // 5. Forgot Password Link
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    // Handle forgot password
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Forgot password?',
                    style: AppTextStyleSU.regular14(
                      AppColors.primaryColor,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),

              const Spacer(), // Pushes button to bottom
              // 6. Export Button
              Padding(
                padding: EdgeInsets.fromLTRB(0, 12, 0, 24),
                child: AppCommonButtonContainer(
                  text: "Export",
                  onPressed: () {},
                  height: 50.h,
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
