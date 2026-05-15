import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/notification/cubit/notification_settings_cubit.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/models/settings/notification.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class CommonNotificationPage extends StatefulWidget {
  final String pageTitle;
  final List<NotificationOption> options;

  const CommonNotificationPage({
    super.key,
    required this.pageTitle,
    required this.options,
  });

  @override
  State<CommonNotificationPage> createState() => _CommonNotificationPageState();
}

class _CommonNotificationPageState extends State<CommonNotificationPage> {
  final Color _navyBlue = const Color(0xFF0B2545);
  final Color _greyText = const Color(0xFF757575);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: widget.pageTitle),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
        child: ListView.separated(
          itemCount: widget.options.length,
          separatorBuilder: (context, index) => SizedBox(height: 30.h),
          itemBuilder: (context, index) {
            final option = widget.options[index];
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text Section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.title,
                        style: AppTextStyleSU.regular18(AppColors.primaryColor),
                      ),
                      8.verticalSpace,
                      Text(
                        option.subtitle,
                        style: AppTextStyleSU.regular14(
                          AppColors.subTextColor2,
                        ).copyWith(height: 1.4),
                      ),
                    ],
                  ),
                ),
                16.horizontalSpace,
                // Custom Switch
                SizedBox(
                  width: 50,
                  child: Switch(
                    value: option.value,
                    activeThumbColor: AppColors.newPrimaryColor,
                    activeTrackColor: AppColors.primaryBlurColor,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: Colors.grey.shade300,
                    trackOutlineColor: WidgetStateProperty.all(
                      Colors.transparent,
                    ),
                    thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
                      if (states.contains(WidgetState.selected)) {
                        return Icon(
                          Icons.check,
                          color: AppColors.textWhiteColor,
                          size: 16,
                        );
                      }
                      return const Icon(
                        Icons.circle,
                        color: Colors.transparent,
                        size: 16,
                      );
                    }),
                    onChanged: (val) {
                      setState(() {
                        option.value = val;
                      });
                      // Call API to update the setting
                      _updateSetting(
                        context,
                        widget.pageTitle,
                        option.title,
                        val,
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Update setting via API based on page title and option title
  void _updateSetting(
    BuildContext context,
    String pageTitle,
    String optionTitle,
    bool value,
  ) {
    final cubit = context.read<NotificationSettingsCubit>();
    String category;
    String? key;

    // Map page title to category
    switch (pageTitle) {
      case 'Property search':
        category = 'property_search';
        key =
            optionTitle.toLowerCase() == 'match' ? 'match' : 'recommendations';
        break;
      case 'Property wishlist':
        category = 'property_wishlist';
        key = null;
        break;
      case 'Roommates':
        category = 'roommates';
        key =
            optionTitle.toLowerCase() == 'match' ? 'match' : 'recommendations';
        break;
      case 'My stays':
        category = 'my_stays';
        if (optionTitle.toLowerCase() == 'payments') {
          key = 'payments';
        } else if (optionTitle.toLowerCase().contains('rent')) {
          key = 'rent_due';
        } else if (optionTitle.toLowerCase() == 'maintenance') {
          key = 'maintenance';
        }
        break;
      case 'My investments':
        category = 'my_investment';
        if (optionTitle.toLowerCase() == 'payments') {
          key = 'payments';
        } else if (optionTitle.toLowerCase().contains('rent')) {
          key = 'rent_due';
        } else if (optionTitle.toLowerCase() == 'maintenance') {
          key = 'maintenance';
        } else if (optionTitle.toLowerCase() == 'schedules') {
          key = 'schedules';
        }
        break;
      case 'Calendar':
        category = 'calendar';
        key = null;
        break;
      case 'My details':
        category = 'my_details';
        key = null;
        break;
      case 'Chats':
        category = 'chats';
        key = optionTitle.toLowerCase();
        break;
      default:
        return; // Unknown category, don't update
    }

    cubit.toggleSetting(category, key, value);
  }
}
