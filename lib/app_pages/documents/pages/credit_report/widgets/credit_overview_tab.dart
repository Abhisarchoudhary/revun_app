import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/documents/pages/credit_report/widgets/equifax_badge.dart';
import 'package:revun/common_widget/step_arc_widget.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

// ---------------------------------------------------------------------------
// Credit Overview Tab
// ---------------------------------------------------------------------------

class CreditOverviewTab extends StatelessWidget {
  const CreditOverviewTab({super.key});

  Widget _bulletRow(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        10.horizontalSpace,
        Padding(
          padding: EdgeInsets.only(top: 6.h, right: 8.w),
          child: Container(
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              color: AppColors.primaryText,
              shape: BoxShape.circle,
            ),
          ),
        ),
        3.horizontalSpace,
        Expanded(
          child: Text(
            text,
            style: AppTextStyleSU.regular16(AppColors.primaryText),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Column(
      children: [
        // 12.verticalSpace,
        Padding(
          padding: EdgeInsets.only(top: 16.h, bottom: 16.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    label,
                    style: AppTextStyleSU.regular16(AppColors.secondaryText),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: AppColors.secondaryText,
                  ),
                ],
              ),
              Text(
                value,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ],
          ),
        ),
        // Container(height: 1, color: const Color(0xFFE5E7EB)),
      ],
    );
  }

  Widget _warningRow(String label) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(top: 16.h, bottom: 16.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    label,
                    style: AppTextStyleSU.regular16(AppColors.secondaryText),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.darkYellowColor,
                    size: 18,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Warning',
                    style: AppTextStyleSU.semiBold14(AppColors.darkYellowColor),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Container(height: 1, color: const Color(0xFFE5E7EB)),
      ],
    );
  }

  Widget _scoreLegendItem(Color color, String label, String range) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 12.w,
          height: 12.h,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        8.horizontalSpace,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyleSU.regular14(AppColors.textSecondary),
              // style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary),
            ),
            4.verticalSpace,
            Text(
              range,
              style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      // padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h),

          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Header row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      AppLocalizations.of(context).creditReportOverview,
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                    ),
                    const EquifaxBadge(),
                  ],
                ),

                32.verticalSpace,

                // Score Gauge
                Center(
                  child: Column(
                    children: [
                      SizedBox(
                        width: 220.w,
                        height: 110.h,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Positioned.fill(
                              child: StepArcWidget(
                                width: 220.w,
                                height: 110.h,
                                gapAngle: 0.08,
                                steps: [
                                  // Low 360–559 = 199pts (active, red)
                                  ArcStep(
                                    color: AppColors.errorColor,
                                    strokeWidth: 10,
                                    value: 249 / 540,
                                  ),
                                  // Fair 560–639 = 80pts
                                  ArcStep(
                                    color: const Color(0x14FB2C36),
                                    strokeWidth: 7,
                                    value: 80 / 540,
                                  ),
                                  // Good 640–699 = 60pts (smallest)
                                  ArcStep(
                                    color: const Color(0x14FB2C36),
                                    strokeWidth: 7,
                                    value: 30 / 540,
                                  ),
                                  // Great 700–759 = 60pts (smallest)
                                  ArcStep(
                                    color: const Color(0x14FB2C36),
                                    strokeWidth: 7,
                                    value: 60 / 540,
                                  ),
                                  // Excellent 760–900 = 140pts (biggest inactive)
                                  ArcStep(
                                    color: const Color(0x14FB2C36),
                                    strokeWidth: 7,
                                    value: 120 / 540,
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(bottom: 10.h, top: 10.h),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '493',
                                    style: TextStyle(
                                      fontSize: 30.sp,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryText,
                                    ),
                                  ),
                                  Text(
                                    AppLocalizations.of(context).creditScorePoor,
                                    style: AppTextStyleSU.regular13(
                                      const Color(0xFF6A7282),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 6.h),
                    ],
                  ),
                ),

                20.verticalSpace,
                Text(
                  AppLocalizations.of(context).creditScoreLabel,
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
                4.verticalSpace,
                Text(
                  AppLocalizations.of(context).creditScoreOutOf900,
                  style: AppTextStyleSU.regular12(AppColors.textSecondary),
                ),
                // SizedBox(height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Debt to income — 14% filled (yellow)
                    Center(
                      child: Column(
                        children: [
                          SizedBox(
                            width: 168.w,
                            height: 110.h,
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                Positioned.fill(
                                  child: StepArcWidget(
                                    width: 168.w,
                                    height: 110.h,
                                    gapAngle: 0.08,
                                    steps: [
                                      ArcStep(
                                        color: AppColors.darkYellowColor,
                                        strokeWidth: 10,
                                        value: 0.28,
                                      ),
                                      ArcStep(
                                        color: AppColors.darkYellowColor,
                                        strokeWidth: 10,
                                        value: 0.36,
                                      ),
                                      ArcStep(
                                        color: const Color(0x1FE8B931),
                                        strokeWidth: 7,
                                        value: 0.36,
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 50.h),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '14%',
                                        style: AppTextStyleSU.semiBold20(
                                          AppColors.primaryColor,
                                        ),
                                      ),
                                      8.verticalSpace,
                                      Text(
                                        '\$1,617 monthly',
                                        style: AppTextStyleSU.regular13(
                                          const Color(0xFF6A7282),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 6.h),
                        ],
                      ),
                    ),
                    // Rent to income — 19% filled (green)
                    Center(
                      child: Column(
                        children: [
                          SizedBox(
                            width: 168.w,
                            height: 110.h,
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                Positioned.fill(
                                  child: StepArcWidget(
                                    width: 168.w,
                                    height: 110.h,
                                    gapAngle: 0.03,
                                    steps: [
                                      ArcStep(
                                        color: AppColors.greenText,
                                        strokeWidth: 10,
                                        value: 0.35,
                                      ),
                                      ArcStep(
                                        color: const Color(0x1A3A9A76),
                                        strokeWidth: 7,
                                        value: 0.325,
                                      ),
                                      ArcStep(
                                        color: const Color(0x1A3A9A76),
                                        strokeWidth: 7,
                                        value: 0.325,
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 50.h),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '19%',
                                        style: AppTextStyleSU.semiBold20(
                                          AppColors.primaryColor,
                                        ),
                                      ),
                                      8.verticalSpace,
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        ).creditScoreGreat,
                                        style: AppTextStyleSU.regular13(
                                          const Color(0xFF6A7282),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 6.h),
                        ],
                      ),
                    ),
                  ],
                ),

                // Two metric cards
                // Row(
                //   crossAxisAlignment: CrossAxisAlignment.start,
                //   children: [
                //     // Debt to income
                //     Expanded(
                //       child: Container(
                //         decoration: BoxDecoration(
                //           borderRadius: BorderRadius.circular(12.r),
                //         ),
                //         padding: EdgeInsets.symmetric(
                //           horizontal: 12.w,
                //           vertical: 14.h,
                //         ),
                //         child: Column(
                //           children: [
                //             SizedBox(
                //               width: 80.w,
                //               height: 80.h,
                //               child: Stack(
                //                 alignment: Alignment.center,
                //                 children: [
                //                   Positioned.fill(
                //                     child: CustomPaint(
                //                       painter: _ArcMetricPainter(
                //                         percentage: 0.14,
                //                         color: const Color(0xFFD4A017),
                //                       ),
                //                     ),
                //                   ),
                //                   Column(
                //                     mainAxisSize: MainAxisSize.min,
                //                     children: [
                //                       Text(
                //                         '14%',
                //                         style: TextStyle(
                //                           fontSize: 18.sp,
                //                           fontWeight: FontWeight.bold,
                //                           color: AppColors.primaryText,
                //                         ),
                //                       ),
                //                       Text(
                //                         '\$1,617 monthly',
                //                         style: AppTextStyleSU.regular10(
                //                           AppColors.textSecondary,
                //                         ),
                //                         textAlign: TextAlign.center,
                //                       ),
                //                     ],
                //                   ),
                //                 ],
                //               ),
                //             ),
                //             SizedBox(height: 10.h),
                //             Text(
                //               'Debt to income',
                //               style: AppTextStyleSU.semiBold13(
                //                 AppColors.primaryText,
                //               ),
                //               textAlign: TextAlign.center,
                //             ),
                //             Text(
                //               'As a % of monthly income',
                //               style: AppTextStyleSU.regular11(
                //                 AppColors.textSecondary,
                //               ),
                //               textAlign: TextAlign.center,
                //             ),
                //           ],
                //         ),
                //       ),
                //     ),

                //     SizedBox(width: 12.w),

                //     // Rent to income
                //     Expanded(
                //       child: Container(
                //         decoration: BoxDecoration(
                //           borderRadius: BorderRadius.circular(12.r),
                //         ),
                //         padding: EdgeInsets.symmetric(
                //           horizontal: 12.w,
                //           vertical: 14.h,
                //         ),
                //         child: Column(
                //           children: [
                //             SizedBox(
                //               width: 80.w,
                //               height: 80.h,
                //               child: Stack(
                //                 alignment: Alignment.center,
                //                 children: [
                //                   Positioned.fill(
                //                     child: CustomPaint(
                //                       painter: _ArcMetricPainter(
                //                         percentage: 0.19,
                //                         color: const Color(0xFF4CAF50),
                //                       ),
                //                     ),
                //                   ),
                //                   Column(
                //                     mainAxisSize: MainAxisSize.min,
                //                     children: [
                //                       Text(
                //                         '19%',
                //                         style: TextStyle(
                //                           fontSize: 18.sp,
                //                           fontWeight: FontWeight.bold,
                //                           color: AppColors.primaryText,
                //                         ),
                //                       ),
                //                       Text(
                //                         'Great',
                //                         style: AppTextStyleSU.regular11(
                //                           const Color(0xFF4CAF50),
                //                         ),
                //                         textAlign: TextAlign.center,
                //                       ),
                //                     ],
                //                   ),
                //                 ],
                //               ),
                //             ),
                //             SizedBox(height: 10.h),
                //             Text(
                //               'Rent to income',
                //               style: AppTextStyleSU.semiBold13(
                //                 AppColors.primaryText,
                //               ),
                //               textAlign: TextAlign.center,
                //             ),
                //             Text(
                //               'As a % of monthly income',
                //               style: AppTextStyleSU.regular11(
                //                 AppColors.textSecondary,
                //               ),
                //               textAlign: TextAlign.center,
                //             ),
                //           ],
                //         ),
                //       ),
                //     ),
                //   ],
                // ),
                20.verticalSpace,
                Padding(
                  padding: EdgeInsetsGeometry.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Text(
                            AppLocalizations.of(context).creditDebtToIncome,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryColor,
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            AppLocalizations.of(
                              context,
                            ).creditPercentOfMonthlyIncome,
                            style: AppTextStyleSU.regular12(
                              AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            AppLocalizations.of(context).creditRentToIncome,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryColor,
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            AppLocalizations.of(
                              context,
                            ).creditPercentOfMonthlyIncome,
                            style: AppTextStyleSU.regular12(
                              AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                36.verticalSpace,

                // Positives card
                Container(
                  width: double.infinity,
                  height: 125.h,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundGreenColor,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            AppLocalizations.of(context).creditPositives,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryColor,
                            ),
                          ),
                          8.horizontalSpace,
                          Container(
                            height: 24.h,
                            width: 33.w,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.verifyColor,
                              borderRadius: BorderRadius.circular(100.r),
                            ),
                            child: Text(
                              '2',
                              style: AppTextStyleSU.semiBold15(Colors.white),
                            ),
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      _bulletRow(
                        AppLocalizations.of(context).creditGoodAffordability,
                      ),
                      SizedBox(height: 5.h),
                      _bulletRow(
                        AppLocalizations.of(context).creditGoodLandlordRef,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 14.h),

                // Warnings card
                Container(
                  width: double.infinity,
                  height: 192.h,
                  decoration: BoxDecoration(
                    color: AppColors.warningBgColor,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  padding: EdgeInsets.all(14.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            AppLocalizations.of(context).creditWarnings,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryColor,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Container(
                            height: 24.h,
                            width: 33.w,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.darkYellowColor,
                              borderRadius: BorderRadius.circular(100.r),
                            ),
                            child: Text(
                              '5',
                              style: AppTextStyleSU.semiBold15(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      _bulletRow(
                        AppLocalizations.of(context).creditHighDebtPayments,
                      ),
                      SizedBox(height: 5.h),
                      _bulletRow(
                        AppLocalizations.of(context).creditFailedIdVerification,
                      ),
                      SizedBox(height: 5.h),
                      _bulletRow(
                        AppLocalizations.of(context).creditLatePayments,
                      ),
                      SizedBox(height: 5.h),
                      _bulletRow(
                        AppLocalizations.of(context).creditPoorCreditScore,
                      ),
                      SizedBox(height: 5.h),
                      _bulletRow(
                        AppLocalizations.of(context).creditPotentialEviction,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 8.h),

          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).creditEquifaxReport,
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),

                24.verticalSpace,

                // Credit Score highlighted row
                Container(
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: const Color(0x0DE32C1B),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    // vertical: 13.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context).creditScoreLabel,
                        style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                      ),
                      Text(
                        '493',
                        style: AppTextStyleSU.semiBold20(
                          const Color(0xFFE7000B),
                        ),
                      ),
                    ],
                  ),
                ),
                8.verticalSpace,
                // Container(height: 1, color: const Color(0xFFE5E7EB)),
                _infoRow(
                  AppLocalizations.of(context).creditMonthlyDebtPayment,
                  '\$1,617',
                ),
                _infoRow(
                  AppLocalizations.of(context).creditTotalDebt,
                  '\$220,863',
                ),
                _warningRow(AppLocalizations.of(context).creditCollections),
                _warningRow(AppLocalizations.of(context).creditBankruptcies),
                _warningRow(AppLocalizations.of(context).creditLegalItems),

                SizedBox(height: 24.h),
                Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    /// 🔵 Color Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Row(
                        children: [
                          _segment(Color(0xFFE7000B), isFirst: true),
                          _gap(),
                          _segment(Color(0xFFFC8B00)),
                          _gap(),
                          _segment(Color(0xFFCBB000)),
                          _gap(),
                          _segment(Color(0xFF4CAF50)),
                          _gap(),
                          _segment(Color(0xFF2E7D32), isLast: true),
                        ],
                      ),
                    ),

                    /// 🔴 Indicator (line + dot ON TOP)
                    Positioned(
                      left: 20, // 👈 adjust karo alignment ke liye
                      top: 0, // 👈 bar ke upar laane ke liye
                      child: Container(
                        color: AppColors.textWhiteColor,
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Container(
                          width: 7,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.errorColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                // Score range bar
                // Column(
                //   crossAxisAlignment: CrossAxisAlignment.start,
                //   children: [
                //     /// 🔴 Indicator (dot + line)

                //     /// 🔵 Color Bar
                //     ClipRRect(
                //       borderRadius: BorderRadius.circular(4),
                //       child: Row(
                //         children: [
                //           _segment(Color(0xFFE7000B), isFirst: true),
                //           Container(
                //             width: 10,
                //             height: 10,
                //             decoration: const BoxDecoration(
                //               color: Color(0xFFE7000B),
                //               shape: BoxShape.circle,
                //             ),
                //           ),
                //           _segment(Color(0xFFE7000B), isFirst: true),
                //           _gap(),
                //           _segment(Color(0xFFFC8B00)),
                //           _gap(),
                //           _segment(Color(0xFFCBB000)),
                //           _gap(),
                //           _segment(Color(0xFF4CAF50)),
                //           _gap(),
                //           _segment(Color(0xFF2E7D32), isLast: true),
                //         ],
                //       ),
                //     ),
                //   ],
                // ),
                // // ClipRRect(
                // //   borderRadius: BorderRadius.circular(4.r),
                // //   child: Row(
                // //     children: [
                // //       Expanded(
                // //         child: Container(
                // //           height: 7.h,
                // //           decoration: const BoxDecoration(
                // //             color: Color(0xFFE7000B),
                // //             borderRadius: BorderRadius.only(
                // //               topLeft: Radius.circular(4),
                // //               bottomLeft: Radius.circular(4),
                // //             ),
                // //           ),
                // //         ),
                // //       ),
                // //       Expanded(
                // //         child: Container(
                // //           height: 7.h,
                // //           color: const Color(0xFFFC8B00),
                // //         ),
                // //       ),
                // //       Expanded(
                // //         child: Container(
                // //           height: 7.h,
                // //           color: const Color(0xFFCBB000),
                // //         ),
                // //       ),
                // //       Expanded(
                // //         child: Container(
                // //           height: 7.h,
                // //           color: const Color(0xFF4CAF50),
                // //         ),
                // //       ),
                // //       Expanded(
                // //         child: Container(
                // //           height: 7.h,
                // //           decoration: const BoxDecoration(
                // //             color: Color(0xFF2E7D32),
                // //             borderRadius: BorderRadius.only(
                // //               topRight: Radius.circular(4),
                // //               bottomRight: Radius.circular(4),
                // //             ),
                // //           ),
                // //         ),
                // //       ),
                // //     ],
                // //   ),
                // // ),

                // SizedBox(height: 14.h),

                // Legend row 1
                30.verticalSpace,

                Row(
                  children: [
                    Expanded(
                      child: _scoreLegendItem(
                        AppColors.errorColor,
                        AppLocalizations.of(context).creditScoreLow,
                        '360-559',
                      ),
                    ),
                    Expanded(
                      child: _scoreLegendItem(
                        AppColors.warningBgColor2,
                        AppLocalizations.of(context).creditScoreFair,
                        '560-639',
                      ),
                    ),
                    Expanded(
                      child: _scoreLegendItem(
                        AppColors.warningColor,

                        AppLocalizations.of(context).creditScoreGood,
                        '640-699',
                      ),
                    ),
                  ],
                ),
                40.verticalSpace,

                Row(
                  children: [
                    Expanded(
                      child: _scoreLegendItem(
                        AppColors.verifyColor,
                        AppLocalizations.of(context).creditScoreGreat,
                        '700-759',
                      ),
                    ),
                    Expanded(
                      child: _scoreLegendItem(
                        const Color(0xFF2E7D32),
                        AppLocalizations.of(context).creditScoreExcellent,
                        '760+',
                      ),
                    ),

                    /// 👇 Empty space maintain karne ke liye
                    const Expanded(child: SizedBox()),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  Widget _segment(Color color, {bool isFirst = false, bool isLast = false}) {
    return Expanded(
      child: Container(
        height: 7,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.only(
            topLeft: isFirst ? const Radius.circular(4) : Radius.zero,
            bottomLeft: isFirst ? const Radius.circular(4) : Radius.zero,
            topRight: isLast ? const Radius.circular(4) : Radius.zero,
            bottomRight: isLast ? const Radius.circular(4) : Radius.zero,
          ),
        ),
      ),
    );
  }

  Widget _gap() => const SizedBox(width: 4);
}
