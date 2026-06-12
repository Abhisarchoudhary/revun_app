import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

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
                  AppLocalizations.of(context).inviteTenantVsOccupantHeading,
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
                          text: AppLocalizations.of(context).inviteTenantTenantsLabel,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                            textHeight: 1.25,
                          ),
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(
                                context,
                              ).inviteTenantTenantsDescription,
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
                          text: AppLocalizations.of(context).inviteTenantOccupantsLabel,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                            textHeight: 1.25,
                          ),
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(
                                context,
                              ).inviteTenantOccupantsDescription,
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
                  AppLocalizations.of(context).inviteTenantAddCoTenantHeading,
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
                16.verticalSpace,
                Text(
                  AppLocalizations.of(context).inviteTenantAddTenantResponsibleFor,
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
                        AppLocalizations.of(context).inviteTenantUploadDocumentsNote,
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
                  AppLocalizations.of(context).inviteTenantNotRegisteredEmailNote,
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
