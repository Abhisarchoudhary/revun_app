import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/invite_tenant/pages/add_tenants/addtetants_sourceIncome.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/app_common_outline_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/models/source_of_income_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class SourceOfIncomeSelectionPage extends StatefulWidget {
  final List<SourceOfIncomeModel> sourceOfIncomeList;
  const SourceOfIncomeSelectionPage({
    super.key,
    required this.sourceOfIncomeList,
  });

  @override
  State<SourceOfIncomeSelectionPage> createState() =>
      _SourceOfIncomeSelectionPageState();
}

class _SourceOfIncomeSelectionPageState
    extends State<SourceOfIncomeSelectionPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).inviteTenantSourceOfIncomeTitle,
        actions: [SvgIcon(assetPath: ImagePath.deleteIcon), 16.horizontalSpace],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 42),
        child: AppCommonButton(
          text: AppLocalizations.of(context).inviteTenantSaveAndNext,
          onPressed: () {
            NavigationService.navigateTo(
              AppRoutes.inviteTenantView,
              arguments: true,
            );
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            32.verticalSpace,
            Expanded(
              child: ListView.separated(
                shrinkWrap: true,
                separatorBuilder: (context, index) => 28.verticalSpace,
                itemCount: widget.sourceOfIncomeList.length,
                itemBuilder: (context, index) {
                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              widget.sourceOfIncomeList[index].occupation ?? '',
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryText,
                              ),
                            ),
                            8.verticalSpace,
                            Text(
                              widget.sourceOfIncomeList[index].sourceOfIncome ??
                                  '',
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SvgIcon(
                        assetPath: ImagePath.rightArrow,
                        height: 13.33.h,
                        width: 6.67.w,
                      ),
                      8.horizontalSpace,
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Center(
                child: AppCommonButtonContainer(
                  onPressed: () {
                    NavigationService.navigateTo(AppRoutes.sourceOfIncomeView);
                  },
                  borderRadius: BorderRadius.circular(16.r),
                  text: AppLocalizations.of(context).inviteTenantAdditionalIncome,
                  width: 211.w,
                  height: 40.h,
                  borderWidth: 1.5,
                  fontStyle: AppTextStyleSU.semiBold14(AppColors.primaryColor),
                  borderColor: AppColors.primaryColor,
                  textColor: AppColors.primaryColor,
                  backgroundColor: AppColors.textWhiteColor,
                  prefixIcon: Icon(
                    Icons.add,
                    color: AppColors.primaryColor,
                    size: 20.sp,
                  ),
                ),
              ),
            ),
            16.verticalSpace,
            // Padding(
            //   padding: EdgeInsets.symmetric(vertical: 16.h),
            //   child: AppCommonOutlineButton(
            //     onPressed: () {
            //       // Navigate back to step 1 to add new income
            //       Navigator.of(context).pushReplacement(
            //         MaterialPageRoute(
            //           builder:
            //               (context) => AddTetantSourceOfIncomeView(
            //             showStepIndicator: false,
            //             initialStep: 1,
            //           ),
            //         ),
            //       );
            //     },
            //     text: "Additional Income",
            //     borderRadius: BorderRadius.circular(16.r),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
