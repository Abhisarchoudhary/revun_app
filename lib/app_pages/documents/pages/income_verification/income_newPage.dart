import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_cubit.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/app_pages/documents/pages/income_verification/income_verification_detail_page.dart';
import 'package:rypm_app/app_pages/documents/pages/pay_stubs/pay_stubs_image_dialog.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

import '../../../../common_widget/app_loader.dart';

class IncomeNewPageView extends StatefulWidget {
  const IncomeNewPageView({super.key});

  @override
  State<IncomeNewPageView> createState() => _IncomeNewPageViewState();
}

class _IncomeNewPageViewState extends State<IncomeNewPageView> {
  bool _isLoading = true;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _initializeDocuments();
  }

  Future<void> _initializeDocuments() async {
    context.read<DocumentsCubit>().init();
    await context.read<DocumentsCubit>().loadDocumentsFromAPI(context);

    setState(() {
      _isLoading = false;
    });
  }

  void _navigateToDetailPage(int index, IncomeVerification incomeVerification) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => IncomeVerificationDetailPageView(
              incomeVerificationIndex: index,
              incomeVerification: incomeVerification,
              title: incomeVerification.title ?? "Income Verification",
            ),
      ),
    );
  }

  int _calculateProgress(IncomeVerification incomeVerification) {
    return incomeVerification.incomeVerificationDoc != null &&
            incomeVerification.incomeVerificationDoc!.isNotEmpty
        ? 100
        : 0;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: CommonAppbar(title: "Income verification letter"),
        body: Center(child: AppLoader()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Padding(
            padding: EdgeInsets.only(left: 4.0),
            child: SvgPicture.asset(
              ImagePath.backThemeIcon,
              height: 40.h,
              width: 40.w,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Income verification letter",
              style: AppTextStyleSU.semiBold16(AppColors.primaryText),
            ),
            // SizedBox(width: 8),
            // InkWell(
            //   onTap: () {
            //     context.read<DocumentsCubit>().openIncomeInfoVerificationDialog(
            //       context,
            //     );
            //   },
            //   child: SvgIcon(
            //     assetPath: ImagePath.infoIcon,
            //     height: 16.h,
            //     width: 16.w,
            //   ),
            // ),
          ],
        ),
      ),
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          final incomeVerificationList = state.incomeVerificationList ?? [];

          if (incomeVerificationList.isEmpty) {
            return Center(
              child: Text(
                'No income verification sources found',
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            children: [
              // Sample Income Verification Image
              InkWell(
                onTap: () {
                  PayStubsImageDialog.show(
                    context,
                    imagePath: ImagePath.immigrationDummyImg10,
                  );
                },
                child: Container(
                  height: 200.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBF6F1),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: AppColors.primaryColor.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Stack(
                      children: [
                        Image.asset(
                          ImagePath.immigrationDummyImg10,
                          width: 361.w,
                          // fit: BoxFit.scaleDown,
                          height: 200.h,
                        ),
                        Positioned(
                          top: 8.h,
                          right: 8.w,
                          child: InkWell(
                            onTap: () {
                              PayStubsImageDialog.show(
                                context,
                                imagePath: ImagePath.immigrationDummyImg10,
                              );
                            },
                            child: Container(
                              padding: EdgeInsets.all(8.w),
                              child: SvgIcon(
                                assetPath: ImagePath.expanded1,
                                height: 20.h,
                                width: 20.w,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              24.verticalSpace,

              // Instructional Text
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                      ).copyWith(height: 24 / 16, letterSpacing: 0),
                      children: [
                        if (_isExpanded) ...[
                          TextSpan(
                            text: "your ",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                          TextSpan(
                            text: " current employment status, income, ",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                          TextSpan(
                            text:
                                "and any government assistance programs, if applicable. Date — Written within the last 60 days. Employer Contact — Name, phone number, and email of HR, manager, supervisor, or any authorized person.Income — How much you earn (any format: hourly, weekly, monthly, yearly). Must show gross pay before taxes, not take-home pay.Start Date — When you began working. Employment Status — State if you are full-time or part-time. If paid hourly, include hours scheduled per week or month.",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                        ] else ...[
                          TextSpan(
                            text:
                                "This letter is issued by your employer to confirm ",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                          TextSpan(
                            text: " your",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                          TextSpan(
                            text: " current employment status, income, a",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                          TextSpan(
                            text: "....",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 24 / 16,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  30.verticalSpace,
                  Center(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isExpanded = !_isExpanded;
                        });
                      },
                      child: Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: Text(
                          _isExpanded ? "Read less" : "Read more",
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                            isUnderline: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              24.verticalSpace,

              // Company Selection Prompt
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Text(
                  "Please select the company below for which you want to upload your income verification letter.",
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryText,
                    textHeight: 24 / 16,
                  ),
                ),
              ),

              24.verticalSpace,

              // Income Source List
              ...incomeVerificationList.asMap().entries.map((entry) {
                final index = entry.key;
                final incomeVerification = entry.value;
                final title = incomeVerification.title ?? "Income Verification";
                final progress = _calculateProgress(incomeVerification);

                return InkWell(
                  onTap: () => _navigateToDetailPage(index, incomeVerification),
                  borderRadius: BorderRadius.circular(16.r),
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    child: Row(
                      children: [
                        // Circular Progress Indicator
                        progress != 100
                            ? SizedBox(
                              width: 48.w,
                              height: 48.h,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 48.w,
                                    height: 48.h,
                                    child: CircularProgressIndicator(
                                      value: progress / 100,
                                      strokeWidth: 4,
                                      backgroundColor:
                                          AppColors.fieldBorderColor,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    "$progress%",
                                    style: AppTextStyleSU.semiBold12(
                                      progress == 100
                                          ? AppColors.verifyColor
                                          : AppColors.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            )
                            : SizedBox(
                              width: 40.w,
                              height: 40.h,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 48.w,
                                    height: 48.h,
                                    child: CircularProgressIndicator(
                                      value: progress / 100,
                                      strokeWidth: 3,
                                      backgroundColor:
                                          AppColors.fieldBorderColor,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 48.w,
                                    height: 48.h,
                                    child: Icon(
                                      Icons.check,
                                      color: AppColors.primaryColor,
                                      size: 30.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                        // : SizedBox(
                        //   width: 48.w,
                        //   height: 48.h,
                        //   child: Icon(
                        //     Icons.check,
                        //     color: AppColors.primaryColor,
                        //     size: 24.sp,
                        //   ),
                        // ),
                        16.horizontalSpace,

                        // Company Name
                        Expanded(
                          child: Text(
                            title,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        8.horizontalSpace,

                        // Chevron Icon
                        Icon(
                          Icons.chevron_right,
                          color: AppColors.primaryColor,
                          size: 24.sp,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ],
          );
        },
      ),
    );
  }
}
