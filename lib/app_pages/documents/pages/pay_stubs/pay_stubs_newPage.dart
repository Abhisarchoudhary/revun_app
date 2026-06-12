import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../../../common_widget/app_loader.dart';
import 'pay_stubs_detail_page.dart';
import 'pay_stubs_image_dialog.dart';

class PayStubsNewPageView extends StatefulWidget {
  const PayStubsNewPageView({super.key});

  @override
  State<PayStubsNewPageView> createState() => _PayStubsNewPageViewState();
}

class _PayStubsNewPageViewState extends State<PayStubsNewPageView> {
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

  void _navigateToDetailPage(int index, PayStubsDocs payStubs) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => PayStubsDetailPageView(
              payStubsIndex: index,
              payStubs: payStubs,
            ),
      ),
    );
  }

  int _calculateProgress(PayStubsDocs payStubs) {
    int uploadedCount = 0;
    if (payStubs.payStubs1 != null && payStubs.payStubs1!.isNotEmpty) {
      uploadedCount++;
    }
    if (payStubs.payStubs2 != null && payStubs.payStubs2!.isNotEmpty) {
      uploadedCount++;
    }
    if (payStubs.payStubs3 != null && payStubs.payStubs3!.isNotEmpty) {
      uploadedCount++;
    }
    return ((uploadedCount / 3) * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).payStubsTitle,
        ),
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
        title: Text(
          AppLocalizations.of(context).payStubsTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          final payStubsList = state.payStubsDocsList ?? [];

          if (payStubsList.isEmpty) {
            return Center(
              child: Text(
                AppLocalizations.of(context).payStubsNoneFound,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            children: [
              // Sample Pay Stub Image
              InkWell(
                onTap: () {
                  PayStubsImageDialog.show(
                    context,
                    imagePath: ImagePath.immigrationDummyImg9,
                  );
                },
                child: Container(
                  height: 200.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFBFA),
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
                          ImagePath.immigrationDummyImg9,
                          // fit: BoxFit.cover,
                          width: double.infinity,
                          height: 200.h,
                        ),
                        Positioned(
                          top: 8.h,
                          right: 8.w,
                          child: InkWell(
                            onTap: () {
                              PayStubsImageDialog.show(
                                context,
                                imagePath: ImagePath.immigrationDummyImg9,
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

                        // Expand icon in top right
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
                            text:
                                AppLocalizations.of(
                                  context,
                                ).payStubsUploadProofPrefix,
                            style: TextStyle(
                              fontFamily: 'Helvetica',
                              fontWeight: FontWeight.w400,
                              fontSize: 16.sp,
                              height: 24 / 16,
                              letterSpacing: 0,
                            ),
                          ),
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).payStubsLastThreePayments,
                            style: TextStyle(
                              fontFamily: 'Helvetica',
                              fontWeight: FontWeight.w700,
                              fontSize: 16.sp,
                              height: 24 / 16,
                              letterSpacing: 0,
                            ),
                          ),
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).payStubsUploadProofDetails,
                            style: TextStyle(
                              fontFamily: 'Helvetica',
                              fontWeight: FontWeight.w400,
                              fontSize: 16.sp,
                              height: 24 / 16,
                              letterSpacing: 0,
                            ),
                          ),
                        ] else ...[
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).payStubsUploadProofPrefix,
                            style: TextStyle(
                              fontFamily: 'Helvetica',
                              fontWeight: FontWeight.w400,
                              fontSize: 16.sp,
                              height: 24 / 16,
                              letterSpacing: 0,
                            ),
                          ),
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).payStubsLastThreePayments,
                            style: TextStyle(
                              fontFamily: 'Helvetica',
                              fontWeight: FontWeight.w700,
                              fontSize: 16.sp,
                              height: 24 / 16,
                              letterSpacing: 0,
                            ),
                          ),
                          TextSpan(
                            text: "....",
                            style: TextStyle(
                              fontFamily: 'Helvetica',
                              fontWeight: FontWeight.w400,
                              fontSize: 16.sp,
                              height: 24 / 16,
                              letterSpacing: 0,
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
                          _isExpanded
                              ? AppLocalizations.of(context).payStubsReadLess
                              : AppLocalizations.of(context).payStubsReadMore,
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
                  AppLocalizations.of(context).payStubsSelectCompanyPrompt,
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryText,
                    textHeight: 24 / 16,
                  ),
                ),
              ),

              24.verticalSpace,

              // Income Source List
              ...payStubsList.asMap().entries.map((entry) {
                final index = entry.key;
                final payStubs = entry.value;
                final title =
                    payStubs.title ?? AppLocalizations.of(context).payStubsItem;
                final progress = _calculateProgress(payStubs);

                return InkWell(
                  onTap: () => _navigateToDetailPage(index, payStubs),
                  borderRadius: BorderRadius.circular(16.r),
                  child: Container(
                    // margin: EdgeInsets.only(bottom: 10.h),
                    padding: EdgeInsets.all(16.w),
                    // decoration: BoxDecoration(
                    //   color: AppColors.textWhiteColor,
                    //   borderRadius: BorderRadius.circular(16.r),
                    //   border: Border.all(
                    //     color:
                    //         progress == 100
                    //             ? AppColors.verifyColor
                    //             : AppColors.fieldBorderColor,
                    //     width: 1.5,
                    //   ),
                    // ),
                    child: Row(
                      children: [
                        // Circular Progress Indicator
                        SizedBox(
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
                                  backgroundColor: AppColors.fieldBorderColor,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ),
                              if (progress == 100)
                                SizedBox(
                                  width: 38.w,
                                  height: 38.h,
                                  child: Icon(
                                    Icons.check,
                                    color: AppColors.primaryColor,
                                    size: 25.sp,
                                  ),
                                )
                              else
                                Text(
                                  "$progress%",
                                  style: AppTextStyleSU.semiBold12(
                                    AppColors.primaryColor,
                                  ),
                                ),
                            ],
                          ),
                        ),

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
