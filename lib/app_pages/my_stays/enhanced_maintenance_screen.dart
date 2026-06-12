import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/my_stays/view/service_category_list_page.dart';
import 'package:revun/common_widget/app_common_outline_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';


class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).enhancedMaintenanceTitle,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      AppLocalizations.of(context).enhancedMaintenanceHighPriority,
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                    ),
                    6.horizontalSpace,
                    SvgIcon(assetPath: ImagePath.downArrowIcon,height: 6.h,width: 10.w,)
                  ],
                ),
                Row(
                  children: [
                    Text(
                      AppLocalizations.of(context).enhancedMaintenanceFilter,
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                    ),
                    const SizedBox(width: 8),
                    SvgIcon(assetPath: ImagePath.filterIcon,height: 22.h,width: 22.w)
                    // const Icon(Icons.tune, size: 22),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 160,
                        height: 160,
                        child: CircularProgressIndicator(
                          value: 0.0, // 0 requests
                          strokeWidth: 10,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            '0',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            AppLocalizations.of(
                              context,
                            ).enhancedMaintenanceRequests,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                16.horizontalSpace,
                Expanded(
                  child: Column(
                    spacing: 12,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatusChip(
                        AppLocalizations.of(context).enhancedMaintenanceCompleted,
                        00,
                        AppColors.primaryColor,
                      ),
                      _buildStatusChip(
                        AppLocalizations.of(context).enhancedMaintenancePending,
                        00,
                        AppColors.activeBorderColor,
                      ),
                      _buildStatusChip(
                        AppLocalizations.of(context).enhancedMaintenanceCanceled,
                        00,
                        AppColors.errorColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            AppCommonOutlineButton(
              borderRadius: BorderRadius.circular(12),
              text: AppLocalizations.of(context).enhancedMaintenanceNewRequest, onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => ServiceCategoryListPage(),));
            },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgIcon(assetPath: ImagePath.addIcon,color: AppColors.primaryText,height: 24.h,width: 24.w,),
                  10.horizontalSpace,
                  Text(
                    AppLocalizations.of(context).enhancedMaintenanceNewRequest,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                ],
              ),),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primaryColor.withOpacity(.1)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyleSU.regular18(AppColors.subTextColor),
          ),

          Container(
            width: 40.w,
            height: 32.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: color
            ),
            child: Text(
              '${NumberFormat("####").format(count)}0',
              style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
            ),
          ),
        ],
      ),
    );
  }
}