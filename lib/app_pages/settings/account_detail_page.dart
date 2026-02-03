import 'package:flutter/material.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/navigation.dart';

class AccountDetailPage extends StatelessWidget {
  const AccountDetailPage({super.key});

  // Define colors to match the design
  final Color _navyBlue = const Color(0xFF0B2545);
  final Color _greyText = const Color(0xFF8F9BB3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Account"),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
          child: Column(
            children: [
              // 1. Name Item
              _buildAccountItem(title: 'Name', subtitle: 'John D'),

              // 2. Phone Number Item (Custom widget for the flag)
              _buildAccountItem(
                title: 'Phone number',
                onTap: () {
                  NavigationService.navigateTo(AppRoutes.phoneDetailPage);
                },
                customSubtitle: Row(
                  children: [
                    // Using Text emoji for the flag to keep code simple and copy-pasteable
                    // You can replace this with Image.asset('assets/canada_flag.png')
                    const Text('🇨🇦', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text(
                      '+1 (***) *** - 4567',
                      style: AppTextStyleSU.regular15(AppColors.subTextColor2),
                    ),
                  ],
                ),
              ),

              // 3. Email Item
              _buildAccountItem(title: 'Email', subtitle: 'joh**@email.com'),

              // 4. Password Item (No subtitle)
              _buildAccountItem(title: 'Password'),
            ],
          ),
        ),
      ),
    );
  }

  /// A reusable widget to build each row in the account list
  Widget _buildAccountItem({
    required String title,
    String? subtitle,
    Widget? customSubtitle,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 16.0,
      ), // Spacing between rows
      child: InkWell(
        onTap: () {
          onTap?.call();
          // Navigate to edit page
        },
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left side: Title and Subtitle
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.primaryColor),
                ),
                // Only show spacing and subtitle if data exists
                if (subtitle != null || customSubtitle != null) ...[
                  const SizedBox(height: 6),
                  customSubtitle ??
                      Text(
                        subtitle!,
                        style: AppTextStyleSU.regular14(
                          AppColors.subTextColor2,
                        ),
                      ),
                ],
              ],
            ),
            // Right side: Arrow Icon
            Icon(Icons.arrow_forward_ios, size: 16, color: _navyBlue),
          ],
        ),
      ),
    );
  }
}
