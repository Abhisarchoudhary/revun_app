import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:rypm_app/app_pages/add_property/pages/key_access/key_access_page.dart';
import 'package:syncfusion_flutter_signaturepad/signaturepad.dart';

class AddPropertySignaturePage extends StatefulWidget {
  const AddPropertySignaturePage({super.key});

  @override
  State<AddPropertySignaturePage> createState() =>
      _AddPropertySignaturePageState();
}

class _AddPropertySignaturePageState extends State<AddPropertySignaturePage> {
  final GlobalKey<SfSignaturePadState> _signatureKey = GlobalKey();
  final GlobalKey<SfSignaturePadState> _initialsKey = GlobalKey();
  final GlobalKey<SfSignaturePadState> _signatureOptionKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: "Signature",
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  32.verticalSpace,

                  // "Choose how you want to sign"
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Choose how you want to ",
                          style: AppTextStyleSU.semiBold20(
                            AppColors.primaryColor,
                            textHeight: 24 / 20,
                          ),
                        ),
                        TextSpan(
                          text: "sign",
                          style: AppTextStyleSU.semiBold20(
                            const Color(0xFF005CE6),
                            textHeight: 24 / 20,
                          ),
                        ),
                      ],
                    ),
                  ),

                  24.verticalSpace,

                  // Initials & Signature card
                  _buildSignatureOptionsCard(),

                  24.verticalSpace,

                  // "Or draw your signature below"
                  Center(
                    child: Text(
                      "Or draw your signature below",
                      style: AppTextStyleSU.semiBold18(
                        AppColors.primaryColor,
                        textHeight: 20 / 18,
                      ),
                    ),
                  ),

                  24.verticalSpace,

                  // Signature Pad
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: const Color(0xFFF3F4F6),
                          width: 1.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14.5.r),
                        child: Stack(
                          children: [
                            // Signature pad
                            SfSignaturePad(
                              key: _signatureKey,
                              backgroundColor: Colors.white,
                              strokeColor: AppColors.primaryColor,
                              minimumStrokeWidth: 2,
                              maximumStrokeWidth: 4,
                            ),
                            // Placeholder illustration
                            IgnorePointer(
                              child: Center(
                                child: Image.asset(
                                  ImagePath.signatureSignImage,
                                  height: 200.h,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  16.verticalSpace,

                  // Confirmation text
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "I confirm ",
                          style: AppTextStyleSU.semiBold14(
                            AppColors.primaryColor,
                            textHeight: 18 / 14,
                          ),
                        ),
                        TextSpan(
                          text:
                              "my electronic signature/initials are legally valid.",
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryColor,
                            textHeight: 18 / 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  12.verticalSpace,
                ],
              ),
            ),
          ),

          // Bottom section
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildSignatureOptionsCard() {
    return Container(
      width: double.infinity,
      height: 124.h,
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.primaryColor,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          // Initials side
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 70.h,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: SfSignaturePad(
                      key: _initialsKey,
                      backgroundColor: const Color(0xFFF9FAFB),
                      strokeColor: AppColors.primaryColor,
                      minimumStrokeWidth: 1.5,
                      maximumStrokeWidth: 3,
                    ),
                  ),
                ),
                4.verticalSpace,
                Text(
                  "Initials",
                  style: AppTextStyleSU.regular18(
                    const Color(0xFF6A7282),
                    textHeight: 20 / 18,
                  ),
                ),
              ],
            ),
          ),
          // Signature side
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 70.h,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: SfSignaturePad(
                      key: _signatureOptionKey,
                      backgroundColor: const Color(0xFFF9FAFB),
                      strokeColor: AppColors.primaryColor,
                      minimumStrokeWidth: 1.5,
                      maximumStrokeWidth: 3,
                    ),
                  ),
                ),
                4.verticalSpace,
                Text(
                  "Signature",
                  style: AppTextStyleSU.regular18(
                    const Color(0xFF6A7282),
                    textHeight: 20 / 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          12.verticalSpace,
          // Next Button
          AppCommonButtonContainer(
            text: "Next",
            height: 50.h,
            onPressed: () {
              context.read<AddPropertyCubit>().initKeyAccess();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const KeyAccessPage(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: AppColors.primaryColor,
            textColor: Colors.white,
          ),
          12.verticalSpace,
          // Progress bar
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // 5 segments, first 4 active
    return Row(
      children: List.generate(5, (index) {
        final isActive = index <= 3;
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 4 ? 5.w : 0),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.primaryColor
                  : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
