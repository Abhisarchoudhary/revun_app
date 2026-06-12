import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/add_property/pages/property_dashboard/edit_property_details_page.dart';

class PropertyDashboardPage extends StatefulWidget {
  const PropertyDashboardPage({super.key});

  @override
  State<PropertyDashboardPage> createState() => _PropertyDashboardPageState();
}

class _PropertyDashboardPageState extends State<PropertyDashboardPage> {
  int _selectedStayTab = 0; // 0: Offers, 1: Active, 2: Moved-out

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark, // For iOS
      ),
      child: Scaffold(
        backgroundColor: Colors.white,

        body: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: 120.h,
          ), // Add padding for BottomNavBar
          child: Column(children: [_buildHeader(), _buildBody()]),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 393.h, // From CSS
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image with Gradient
          Image.asset(
            ImagePath.livingSpaceImage,
            fit: BoxFit.cover,
            color: const Color(0xFF99A1AF),
            colorBlendMode: BlendMode.color,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.1),
                  Colors.black.withOpacity(0.6),
                ],
                stops: const [0.6, 0.8, 1.0],
              ),
            ),
          ),
          // Status Bar Overlay (Time Battery) - Skipping as it's system UI

          // AppBar Actions
          Positioned(
            top: 60.h,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Back Button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 48.w,
                      height: 48.h,
                      color: Colors.transparent, // Hit test
                      alignment: Alignment.center,
                      child: SvgIcon(
                        assetPath: ImagePath.whiteBackIcon,
                        color: Colors.white,
                        height: 20.sp,
                        width: 20.sp,
                      ),
                    ),
                  ),
                  // 3 Dots Button
                  Container(
                    width: 48.w,
                    height: 48.h,
                    color: Colors.transparent,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.more_vert,
                      color: Colors.white,
                      size: 32.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Edit Button
          Positioned(
            top: 280.h, // From Figma
            right: 16.w,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(40.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF001D3D).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(40.r),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit, color: Colors.white, size: 16.sp),
                      8.horizontalSpace,
                      Text(
                        AppLocalizations.of(context).addPropertyEdit,
                        style: AppTextStyleSU.regular16(Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Address Overlay
          Positioned(
            top: 329.h,
            left: 0,
            right: 0,
            child: ClipRect(
              child: Container(
                height: 64.h,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF001D3D).withOpacity(0.3),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: Colors.white,
                        size: 24.sp,
                      ),
                      10.horizontalSpace,
                      Expanded(
                        child: Text(
                          AppLocalizations.of(
                            context,
                          ).propertyDashboardSampleAddress,
                          style: AppTextStyleSU.regular16(
                            Colors.white,
                          ).copyWith(fontSize: 16.sp, height: 1.2),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Container(
      color: Colors.white, // Background
      child: Column(
        children: [
          // Edit Property Details Section
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  settings: const RouteSettings(
                    name: 'EditPropertyDetailsPage',
                  ),
                  builder: (context) => const EditPropertyDetailsPage(),
                ),
              );
            },
            child: _buildEditDetailsSection(),
          ),

          // Quick Actions (Maintenance, Tours, Services)
          _buildQuickActions(),

          // Stays Section
          _buildStaysSection(),

          // Property Transactions
          _buildTransactionsSection(),

          // Hire Manager Banner
          _buildHireManagerBanner(),

          32.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildEditDetailsSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // Progress Circle
              SizedBox(
                width: 40.w,
                height: 40.h,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: 0.2, // 20%
                      backgroundColor: const Color(0xFFE5E7EB),
                      color: const Color(0xFF005CE6),
                      strokeWidth: 4,
                    ),
                    Text(
                      "20%",
                      style: AppTextStyleSU.bold10(const Color(0xFF001D3D)),
                    ),
                  ],
                ),
              ),
              12.horizontalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).propertyDashboardEditDetailsTitle,
                    style: AppTextStyleSU.regular18(
                      const Color(0xFF001D3D),
                      textHeight: 1.1,
                    ),
                  ),
                  3.verticalSpace,
                  Text(
                    AppLocalizations.of(
                      context,
                    ).propertyDashboardEditDetailsSubtitle,
                    style: AppTextStyleSU.regular14(
                      const Color(0xFF6A7282),
                      textHeight: 1.1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SvgIcon(
            assetPath: ImagePath.pencilIcon,
            color: const Color(0xFF001D3D),
            height: 38.sp,
            width: 38.sp,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildQuickActionItem(
            AppLocalizations.of(context).propertyDashboardMaintenance,
            ImagePath.maintenanceToolIcon,
          ),
          _buildQuickActionItem(
            AppLocalizations.of(context).propertyDashboardTours,
            ImagePath.ownerCalenderIcon,
          ),
          _buildQuickActionItem(
            AppLocalizations.of(context).propertyDashboardServices,
            ImagePath.serviceCartIcon,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(String label, String iconPath) {
    return Container(
      width: 104.w, // Slightly wider to fit text if needed
      height: 104.w, // Square aspect ratio
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFF3F4F6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgIcon(
            assetPath: iconPath,
            color: const Color(0xFF001D3D),
            height: 32.sp,
            width: 32.sp,
          ),
          18.verticalSpace,
          Text(
            label,
            style: AppTextStyleSU.medium14(const Color(0xFF6A7282)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStaysSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).propertyDashboardStays,
                style: AppTextStyleSU.bold20(
                  const Color(0xFF001D3D),
                ).copyWith(fontWeight: FontWeight.w700),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16.sp,
                color: const Color(0xFF001D3D),
              ),
            ],
          ),
          16.verticalSpace,
          // Tabs
          Row(
            children: [
              _buildTab(AppLocalizations.of(context).propertyDashboardOffers, 0),
              _buildTab(AppLocalizations.of(context).propertyDashboardActive, 1),
              _buildTab(
                AppLocalizations.of(context).propertyDashboardMovedOut,
                2,
              ),
            ],
          ),
          30.verticalSpace,
          // Content
          Center(
            child: Text(
              AppLocalizations.of(context).propertyDashboardNoOffersYet,
              style: AppTextStyleSU.regular18(const Color(0xFF6A7282)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedStayTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedStayTab = index;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          border:
              isSelected
                  ? Border(
                    bottom: BorderSide(
                      color: const Color(0xFF001D3D),
                      width: 2.h,
                    ),
                  )
                  : null,
        ),
        child: Text(
          title,
          style:
              isSelected
                  ? AppTextStyleSU.bold18(
                    const Color(0xFF001D3D),
                  ).copyWith(fontWeight: FontWeight.w700)
                  : AppTextStyleSU.regular18(const Color(0xFF6A7282)),
        ),
      ),
    );
  }

  Widget _buildTransactionsSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgIcon(
                    assetPath: ImagePath.lineGraphIcon,
                    color: const Color(0xFF001D3D),
                    height: 24.sp,
                    width: 24.sp,
                  ),
                  24.horizontalSpace,
                  Text(
                    AppLocalizations.of(context).propertyDashboardTransactions,
                    style: AppTextStyleSU.regular20(const Color(0xFF001D3D)),
                  ),
                ],
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16.sp,
                color: const Color(0xFF001D3D),
              ),
            ],
          ),
          16.verticalSpace,
          Text(
            AppLocalizations.of(context).propertyDashboardTransactionsEmpty,
            style: AppTextStyleSU.regular16(const Color(0xFF6A7282)),
          ),
          4.verticalSpace,

          // Summary Card
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              // border: Border.all(color: const Color(0xFFF3F4F6)),
            ),
            child: Column(
              children: [
                // Net Income
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context).propertyDashboardNetIncome,
                          style: AppTextStyleSU.regular14(
                            const Color(0xFF727B8C),
                          ),
                        ),
                        4.verticalSpace,
                        Text(
                          "\$0",
                          style: AppTextStyleSU.regular24(
                            const Color(0xFF001D3D),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                16.verticalSpace,
                // Income & Expenses
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context).propertyDashboardIncome,
                            style: AppTextStyleSU.regular14(
                              const Color(0xFF727B8C),
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            "\$0.00",
                            style: AppTextStyleSU.regular20(
                              const Color(0xFF005CE6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).propertyDashboardExpenses,
                            style: AppTextStyleSU.regular14(
                              const Color(0xFF727B8C),
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            "\$0.00",
                            style: AppTextStyleSU.regular20(
                              const Color(0xFFE7000B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                34.verticalSpace,
                // Chart Placeholder
                // Chart
                SizedBox(
                  height: 220.h,
                  width: double.infinity,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 1,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: const Color(0xFFF3F4F6),
                            strokeWidth: 1,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 32,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              const style = TextStyle(
                                color: Color(0xFF6A7282),
                                fontWeight: FontWeight.w400,
                                fontSize: 12,
                              );
                              final l10n = AppLocalizations.of(context);
                              String text;
                              switch (value.toInt()) {
                                case 0:
                                  text = l10n.propertyDashboardMonthMar;
                                  break;
                                case 1:
                                  text = l10n.propertyDashboardMonthApr;
                                  break;
                                case 2:
                                  text = l10n.propertyDashboardMonthMay;
                                  break;
                                case 3:
                                  text = l10n.propertyDashboardMonthJun;
                                  break;
                                case 4:
                                  text = l10n.propertyDashboardMonthJul;
                                  break;
                                case 5:
                                  text = l10n.propertyDashboardMonthAug;
                                  break;
                                default:
                                  return Container();
                              }
                              return Text(text, style: style);
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              const style = TextStyle(
                                color: Color(0xFF6A7282),
                                fontWeight: FontWeight.w400,
                                fontSize: 12,
                              );
                              String text;
                              switch (value.toInt()) {
                                case 1:
                                  text = '\$1k';
                                  break;
                                case 2:
                                  text = '\$2k';
                                  break;
                                case 3:
                                  text = '\$3k';
                                  break;
                                case 4:
                                  text = '\$4k';
                                  break;
                                default:
                                  return Container();
                              }
                              return Text(
                                text,
                                style: style,
                                textAlign: TextAlign.left,
                              );
                            },
                            reservedSize: 40,
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      minX: 0,
                      maxX: 5,
                      minY: 0,
                      maxY: 4,
                      lineBarsData: [],
                    ),
                  ),
                ),
              ],
            ),
          ),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildHireManagerBanner() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: LinearGradient(
          colors: [
            const Color(0xFFD9E8FF).withOpacity(0.4),
            const Color(0xFFB4D4FE).withOpacity(0.4),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).propertyDashboardHireManagerTitle,
                      style: AppTextStyleSU.semiBold18(const Color(0xFF001D3D)),
                    ),
                    12.verticalSpace,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBulletText(
                          AppLocalizations.of(
                            context,
                          ).propertyDashboardHireManagerBullet1,
                        ),
                        _buildBulletText(
                          AppLocalizations.of(
                            context,
                          ).propertyDashboardHireManagerBullet2,
                        ),
                        _buildBulletText(
                          AppLocalizations.of(
                            context,
                          ).propertyDashboardHireManagerBullet3,
                        ),
                        _buildBulletText(
                          AppLocalizations.of(
                            context,
                          ).propertyDashboardHireManagerBullet4,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Building Icon
              SvgIcon(
                assetPath: ImagePath.building06Icon,
                color:
                    Colors
                        .white, // Can be changed to fit actual color from Figma
                height:
                    80.sp, // Adjusted to better match proportion in screenshot
                width: 80.sp,
              ),
            ],
          ),
          16.verticalSpace,
          Row(
            children: [
              Text(
                AppLocalizations.of(context).propertyDashboardLearnMore,
                style: AppTextStyleSU.semiBold16(const Color(0xFF005CE6)),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 75.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: const Color(0xFF001D3D),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  AppLocalizations.of(context).propertyDashboardHireUs,
                  style: AppTextStyleSU.semiBold16(const Color(0xFF001D3D)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBulletText(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "•  ",
            style: AppTextStyleSU.regular14(const Color(0xFF6A7282)).copyWith(
              fontSize: 16.sp, // slightly larger bullet
              height: 1.2,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: AppTextStyleSU.regular14(
                const Color(0xFF6A7282),
              ).copyWith(height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}
