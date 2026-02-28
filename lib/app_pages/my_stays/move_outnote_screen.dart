import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_common_outline_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class MoveOutNoteScreen extends StatelessWidget {
  const MoveOutNoteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Give notice",),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 0),
          child: AppCommonButton(text: "Next", onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "This will be working after Integration",
                  ),
                ),
              );
          },),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              8.verticalSpace,
              RichText(text: TextSpan(
                text: "Important Move-Out",
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                children: [TextSpan(
                text: " Note",style: AppTextStyleSU.semiBold20(AppColors.blueSegment)
              ),],),),
              const SizedBox(height: 24),
              Text(
                "To ensure a smooth move-out & full deposit return:",
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBulletPoint(
                      "Deep clean the home",
                      AppColors.primaryText,
                    ),
                    const SizedBox(height: 8),
                    _buildBulletPoint(
                      "Return the property in its original, undamaged condition",
                      AppColors.primaryText,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Using professional cleaners is recommended to avoid deductions during the final inspection.",
                style: AppTextStyleSU.semiBold16(AppColors.primaryText,textHeight: 22/16),
                textAlign: TextAlign.start,
              ),
              const SizedBox(height: 24),

              // Service Cards
              _buildServiceCard(
                title: "Leave the Cleaning to Us!",
                subtitle: "Moving out? We'll handle the cleaning for you.",
                buttonText: "Get a quote!",
              ),
              const SizedBox(height: 16),

              _buildServiceCard(
                title: "Need Help Moving-out?",
                subtitle: "Seamless move-out support for a stress-free transition.",
                buttonText: "Get a quote!",
              ),
              const SizedBox(height: 16),

              _buildServiceCard(
                title: "Combo Offer!",
                subtitle: "Let us handle the heavy lifting and the cleaning.Book a bundle and save 20%!",
                buttonText: "Get a quote!",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4.0, right: 8.0),
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: AppTextStyleSU.regular16(color),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceCard({
    required String title,
    required String subtitle,
    required String buttonText,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.fieldBorderColor)
      ),
      child: Row(
        children: [
          Image.asset(ImagePath.tenantPlacement,height: 120.h,width: 149.w,fit: BoxFit.cover,),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: AppTextStyleSU.regular14(AppColors.secondaryText,textHeight: 18/14),
                ),
                const SizedBox(height: 16),
                AppCommonOutlineButton(
                  height: 36.h,
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(16),
                  borderWidth: 1.5,
                  fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  text: buttonText, onPressed: () {

                },),
              ],
            ),
          ),
        ],
      ),
    );
  }
}