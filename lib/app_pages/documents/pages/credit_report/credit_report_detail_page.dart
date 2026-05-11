import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rypm_app/common_widget/step_arc_widget.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:super_tooltip/super_tooltip.dart';

class CreditReportDetailPage extends StatefulWidget {
  const CreditReportDetailPage({super.key});

  @override
  State<CreditReportDetailPage> createState() => _CreditReportDetailPageState();
}

class _CreditReportDetailPageState extends State<CreditReportDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _tabs = [
    'Credit Overview',
    'Public Record',
    'Debt Overview',
    'Tradelines',
    'Profile',
    'Legals',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: 20,
            color: AppColors.primaryText,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Credit Report',
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: AppColors.primaryText),
            onPressed: () {},
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(48.h),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: AppColors.primaryText,
              unselectedLabelColor: AppColors.textSecondary,
              dividerColor: Colors.transparent,
              indicatorColor: AppColors.primaryText,
              indicatorWeight: 2.0,
              labelStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
              unselectedLabelStyle: AppTextStyleSU.regular16(
                AppColors.textSecondary,
              ),
              tabs: _tabs.map((t) => Tab(text: t)).toList(),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          const _CreditOverviewTab(),
          const _PublicRecordTab(),
          const _PlaceholderTab(title: 'Debt Overview'),
          const _PlaceholderTab(title: 'Tradelines'),
          const _PlaceholderTab(title: 'Profile'),
          const _PlaceholderTab(title: 'Legals'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Credit Overview Tab
// ---------------------------------------------------------------------------

class _CreditOverviewTab extends StatelessWidget {
  const _CreditOverviewTab();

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
                      'Credit Report Overview',
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                    ),
                    _EquifaxBadge(),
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
                                    'Poor',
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
                  'Credit Score',
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
                4.verticalSpace,
                Text(
                  'Out of 900',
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
                                        'Great',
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
                            'Debt to income',
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryColor,
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            'As a % of monthly income',
                            style: AppTextStyleSU.regular12(
                              AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            'Rent to income',
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryColor,
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            'As a % of monthly income',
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
                            'Positives',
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
                      _bulletRow('Good rent to income affordability'),
                      SizedBox(height: 5.h),
                      _bulletRow('Good landlord reference'),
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
                            'Warnings',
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
                      _bulletRow('High debt payments'),
                      SizedBox(height: 5.h),
                      _bulletRow('Failed ID verification'),
                      SizedBox(height: 5.h),
                      _bulletRow('Late payments'),
                      SizedBox(height: 5.h),
                      _bulletRow('Poor credit score'),
                      SizedBox(height: 5.h),
                      _bulletRow('Potential eviction record found'),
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
                  'Equifax Credit Report',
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
                        'Credit Score',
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
                _infoRow('Monthly debt payment', '\$1,617'),
                _infoRow('Total debt', '\$220,863'),
                _warningRow('Collections'),
                _warningRow('Bankruptcies'),
                _warningRow('Legal items'),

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
                        'Low',
                        '360-559',
                      ),
                    ),
                    Expanded(
                      child: _scoreLegendItem(
                        AppColors.warningBgColor2,
                        'Fair',
                        '560-639',
                      ),
                    ),
                    Expanded(
                      child: _scoreLegendItem(
                        AppColors.warningColor,

                        'Good',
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
                        'Great',
                        '700-759',
                      ),
                    ),
                    Expanded(
                      child: _scoreLegendItem(
                        const Color(0xFF2E7D32),
                        'Excellent',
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

// ---------------------------------------------------------------------------
// Equifax Badge
// ---------------------------------------------------------------------------

class _EquifaxBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/temp_images/Revun Tenant Powered By (1).jpg',
      height: 39.h,
      fit: BoxFit.contain,
    );
  }
}

// ---------------------------------------------------------------------------
// Public Record Tab
// ---------------------------------------------------------------------------

class _PublicRecordTab extends StatelessWidget {
  const _PublicRecordTab();

  Widget _sectionHeader(String title, {bool showInfo = false, int? count}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(
              title,
              style: AppTextStyleSU.semiBold20(AppColors.primaryText),
            ),
            if (showInfo) ...[
              12.horizontalSpace,
              Icon(
                Icons.info_outline,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ],
          ],
        ),
        if (count != null)
          Text(
            count.toString(),
            style: AppTextStyleSU.regular16(AppColors.textSecondary),
          ),
      ],
    );
  }

  Widget _overviewRow(
    String label, {
    bool hasInfo = false,
    String? infoString,
    required bool isWarning,
    bool isLast = false,
  }) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    label,
                    style: AppTextStyleSU.regular16(AppColors.textSecondary),
                  ),
                  if (hasInfo) ...[
                    8.horizontalSpace,
                    SuperTooltip(
                      interactionConfig: InteractionConfiguration(
                        hideOnBarrierTap: true,
                        hideOnTap: true,
                      ),
                      barrierConfig: BarrierConfiguration(
                        show: true,
                        color: Colors.transparent,
                      ),
                      constraints: BoxConstraints(maxWidth: 252.w),
                      style: TooltipStyle(
                        backgroundColor: Color(0xFF333333),
                        borderRadius: 8,
                      ),
                      content: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          infoString ?? "",
                          style: AppTextStyleSU.regular14(
                            Colors.white,
                          ).copyWith(height: 1.3),
                        ),
                      ),
                      child: Icon(
                        Icons.info_outline,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
              if (isWarning)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.darkYellowColor,
                      size: 16,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Warning',
                      style: AppTextStyleSU.semiBold14(
                        AppColors.darkYellowColor,
                      ),
                    ),
                  ],
                )
              else
                SvgPicture.asset(
                  'assets/svg_icons/Revun Tenant Icon.svg',
                  width: 30,
                  height: 30,
                ),
            ],
          ),
        ),
        // if (!isLast) Container(height: 1, color: const Color(0xFFE5E7EB)),
      ],
    );
  }

  Widget _inquiryRow(String date, String name, {bool isLast = false}) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: AppTextStyleSU.regular16(AppColors.textSecondary),
              ),
              Text(
                name,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 20 / 16,
                ),
              ),
            ],
          ),
        ),
        // if (!isLast) Container(height: 1, color: const Color(0xFFE5E7EB)),
      ],
    );
  }

  Widget _cardHeaderRow(String leftLabel, String rightValue) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8.r),
          topRight: Radius.circular(8.r),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            leftLabel,
            style: AppTextStyleSU.semiBold16(AppColors.textSecondary),
          ),
          Text(
            rightValue,
            style: AppTextStyleSU.semiBold16(AppColors.primaryText),
          ),
        ],
      ),
    );
  }

  Widget _cardRow(String label, String value, {bool isLast = false}) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppTextStyleSU.regular16(AppColors.textSecondary),
              ),
              Text(
                value,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 20 / 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Public Record Overview ──────────────────────────────────────
          _sectionHeader('Public Record Overview', showInfo: true),
          SizedBox(height: 16.h),
          _overviewRow('Public court records', isWarning: false),
          _overviewRow('Adverse media search', isWarning: true),
          _overviewRow('Fraud watchlist', isWarning: false),
          _overviewRow('Known affiliations', isWarning: false),
          _overviewRow('Global clearance check', isWarning: false),
          _overviewRow(
            'Openroom',
            hasInfo: true,
            isWarning: true,
            infoString:
                "Scans the Openroom database for crowdsourced court orders, monetary judgments, or eviction records uploaded by other landlords. A warning indicates a potential match found in their records.",
          ),
          _overviewRow(
            'CanLII',
            hasInfo: true,
            isWarning: true,
            infoString:
                "Checks the Canadian Legal Information Institute for publicly accessible decisions from provincial courts and administrative tribunals (like the LTB). This helps identify past legal disputes involving the applicant.",
          ),
          _overviewRow(
            'SOQUIJ / TAL',
            hasInfo: true,
            isWarning: true,
            infoString:
                "Searches Quebec-specific legal databases, including the Tribunal administratif du logement (TAL). It identifies previous rental board hearings, judgments, or filings within the province of Quebec.",
          ),
          _overviewRow('Public safety check', isWarning: false),
          _overviewRow('Other searches', isWarning: false, isLast: true),
          24.verticalSpace,

          // ── Local Inquiries ─────────────────────────────────────────────
          _sectionHeader('Local Inquiries', count: 4),
          24.verticalSpace,
          _inquiryRow('Jun 21, 2020', 'TDCT Bank'),
          _inquiryRow('Sept 05, 2019', 'CAPONE Bank'),
          _inquiryRow('May 28, 2019', 'IA Auto Finance Inc'),
          _inquiryRow(
            'Nov 04, 2017',
            'Northbattleford\n           Hyundai',
            isLast: true,
          ),

          24.verticalSpace,

          // ── Bankruptcies ────────────────────────────────────────────────
          _sectionHeader('Bankruptcies', count: 1),
          24.verticalSpace,
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                _cardHeaderRow('Trustee company', 'ECKERT Associates'),
                14.verticalSpace,
                _cardRow('Intent or disposition', 'Discharged'),
                _cardRow('Liability amount', '\$\$86,000'),
                _cardRow('Assets', '-'),
                _cardRow('Date filed', 'Feb 02, 2018'),
                _cardRow('Account type', 'Individual account'),
                _cardRow(
                  'Trustee \nname',
                  '*****00181 OFF SUP BKRPT',
                  isLast: true,
                ),
              ],
            ),
          ),

          40.verticalSpace,

          // ── Collections ─────────────────────────────────────────────────
          _sectionHeader('Collections', count: 1),
          24.verticalSpace,
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                _cardHeaderRow('Creditor name', 'Cash money'),
                _cardRow('Balance amount', '-'),
                _cardRow('Original amount', '-'),
                _cardRow('Collections agency', '-'),
                _cardRow('Narratives', '-'),
                _cardRow('Assigned date', 'Sept 01, 2020'),
                _cardRow('Date reported', '-'),
                _cardRow('Date paid', 'Sept 01, 2020'),
                _cardRow('Paid / Unpaid', 'Unpaid', isLast: true),
              ],
            ),
          ),

          40.verticalSpace,

          // ── Secured Loans ────────────────────────────────────────────────
          _sectionHeader('Secured Loans', count: 1),
          24.verticalSpace,
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                _cardHeaderRow('Creditor name', 'Bank of Montreal'),
                _cardRow('Original balance', '\$23,456'),
                _cardRow('Court entity', '-'),
                _cardRow('Narratives', '-'),
                _cardRow('Date filed', 'Sept 01, 2020'),
                _cardRow('Maturity date', '-'),
                _cardRow('Joint status', '-', isLast: true),
              ],
            ),
          ),

          40.verticalSpace,

          // ── Liens ────────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Liens',
                style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              ),
              Container(
                height: 27.h,
                width: 92.w,
                alignment: Alignment.center,
                // 👈 ADD THIS
                decoration: BoxDecoration(
                  color: AppColors.selectedBGColor,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  'None found',
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.regular14(AppColors.textSecondary),
                ),
              ),
            ],
          ),

          44.verticalSpace,

          // ── Legal Items ──────────────────────────────────────────────────
          _sectionHeader('Legal Items', count: 1),
          SizedBox(height: 16.h),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                _cardHeaderRow('Plaintiff', 'CIBC'),
                _cardRow('Court entity', '057VS45033 BC REGINA'),
                _cardRow('Case number', '12341234'),
                _cardRow('Amount', '\$75,618'),
                _cardRow('Date filed', 'Sept 01, 2020'),
                _cardRow('Date satisfied', '-'),
                _cardRow('Description', '-', isLast: true),
              ],
            ),
          ),

          44.verticalSpace,

          // ── Consumer Statements ──────────────────────────────────────────
          _sectionHeader('Consumer Statements', count: 1),
          24.verticalSpace,
          Text(
            'Jan 12, 2021',
            style: AppTextStyleSU.semiBold16(AppColors.textSecondary),
          ),
          SizedBox(height: 16.h),
          Text(
            '**** WARNING ****\nALERT TO VERIFY CONSUMER\'S IDENTITY - PLEASE CONTACT CONSUMER AT\n(404)-874-3753 BEFORE EXTENDING \nCREDIT',
            style: AppTextStyleSU.regular16(
              AppColors.primaryText,
              textHeight: 20 / 16,
            ).copyWith(letterSpacing: 0.2),
          ),

          40.verticalSpace,

          // ── Credit File Metadata ─────────────────────────────────────────
          _sectionHeader('Credit File Metadata', count: 1),
          SizedBox(height: 16.h),
          _inquiryRow('File open date', 'Sept 01, 1979'),
          _inquiryRow('Date of last activity', 'Sept 01, 2020'),
          _inquiryRow('Date of request', 'Sept 01, 2020'),
          _inquiryRow('Hit result', 'HIT'),
          _inquiryRow('Data warning messages', '-'),
          _inquiryRow('Alert indicators', '-', isLast: true),

          SizedBox(height: 32.h),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Placeholder Tab
// ---------------------------------------------------------------------------

class _PlaceholderTab extends StatelessWidget {
  final String title;

  const _PlaceholderTab({required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$title\nComing Soon',
        textAlign: TextAlign.center,
        style: AppTextStyleSU.regular16(AppColors.textSecondary),
      ),
    );
  }
}
