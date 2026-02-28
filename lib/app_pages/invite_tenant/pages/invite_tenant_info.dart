import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class InviteTenantInfo extends StatelessWidget {
  const InviteTenantInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadiusGeometry.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          8.verticalSpace,
          Container(
            height: 3,
            width: 100.w,
            decoration: BoxDecoration(color: Colors.grey),
          ),
          28.verticalSpace,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Tenant vs. occupant:",
                  style: AppTextStyleSU.semiBold18(
                    AppColors.primaryText,
                    textHeight: 1.25,
                  ),
                ),
                16.verticalSpace,
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        "•",
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                    ),

                    8.horizontalSpace,
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: "Tenants",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                            textHeight: 1.25,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  " are legally responsible for paying rent, following lease terms, and maintaining the property.",
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                                textHeight: 20 / 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        "•",
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                    ),

                    8.horizontalSpace,
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: "Occupants",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                            textHeight: 1.25,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  " live in the unit under a tenant’s responsibility but have no legal or financial obligations.",
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                                textHeight: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                24.verticalSpace,
                Text(
                  "Add a co-tenant:",
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
                16.verticalSpace,
                Text(
                  "To add a tenant, do so now—they’ll be responsible for:",
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryText,
                    textHeight: 1.25,
                  ),
                ),
                16.verticalSpace,
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        "•",
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                    ),

                    8.horizontalSpace,
                    Expanded(
                      child: Text(
                        "Upload required documents (Government ID, proof of income, etc.) for the owner to verify financial eligibility. they will also need to accept all lease terms and conditions.",
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                          textHeight: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                Text(
                  "If the user is not already registered on the RYPM app, They will receive an email invitation to sign up before they can proceed.",
                  style: AppTextStyleSU.semiBold14(
                    AppColors.primaryText,
                    textHeight: 1.25,
                  ),
                ),
                40.verticalSpace,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
