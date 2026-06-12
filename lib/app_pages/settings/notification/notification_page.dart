import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/notification/common_notification_page.dart';
import 'package:revun/app_pages/settings/notification/cubit/notification_settings_cubit.dart';
import 'package:revun/app_pages/settings/notification/cubit/notification_settings_state.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/settings/notification.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  bool _hasInitialized = false;

  // Color constants extracted from the image
  final Color _navyBlue = const Color(0xFF0B2545);
  final Color _greyText = const Color(0xFF757575);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Fetch notification settings from API when dependencies change (after BlocProvider is available)
    if (!_hasInitialized) {
      _hasInitialized = true;
      context.read<NotificationSettingsCubit>().fetchSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).notificationsTitle),
      body: BlocBuilder<NotificationSettingsCubit, NotificationSettingsState>(
        builder: (context, state) {
          if (state.isLoading && state.settings == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorMessage != null && state.settings == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    state.errorMessage ??
                        AppLocalizations.of(context).notificationsLoadError,
                    style: TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<NotificationSettingsCubit>().fetchSettings();
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          final settings = state.settings;
          final masterNotification = _calculateMasterNotification(settings);
          final emailNotification = settings?.email ?? false;
          final smsNotification = settings?.sms ?? false;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.sp),

                  // --- Header Section ---
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context).notificationsTitle,
                            style: AppTextStyleSU.regular18(
                              AppColors.primaryColor,
                            ),
                          ),
                          8.verticalSpace,
                          SizedBox(
                            width: 280.w,
                            child: Text(
                              AppLocalizations.of(context).notificationsDescription,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor2,
                                textHeight: 1.4,
                              ),
                            ),
                          ),
                          // Custom Switch with Checkmark
                        ],
                      ),
                      Spacer(),
                      _buildCustomSwitch(
                        value: settings?.notification ?? false,
                        onChanged: (val) async {
                          await context
                              .read<NotificationSettingsCubit>()
                              .toggleSetting('notification', null, val);
                          // Toggle all notifications
                          // _toggleAllNotifications(context, val);
                        },
                      ),
                    ],
                  ),
                  30.verticalSpace,

                  // --- Menu List ---
                  // We use a helper method to keep code clean
                  _buildMenuItem(context, 'Property search', settings),
                  _buildMenuItem(context, 'Property wishlist', settings),
                  _buildMenuItem(context, 'Roommates', settings),
                  _buildMenuItem(context, 'My stays', settings),
                  _buildMenuItem(context, 'My investments', settings),
                  _buildMenuItem(context, 'Calendar', settings),
                  _buildMenuItem(context, 'My details', settings),
                  _buildMenuItem(context, 'Chats', settings),

                  SizedBox(height: 30.sp),

                  // --- Bottom Toggles ---
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildBottomToggle(AppLocalizations.of(context).email, emailNotification, (
                          val,
                        ) async {
                          await context
                              .read<NotificationSettingsCubit>()
                              .toggleSetting('email', null, val);
                        }),
                        const SizedBox(
                          width: 40,
                        ), // Space between the two toggles
                        _buildBottomToggle(AppLocalizations.of(context).notificationsSms, smsNotification, (val) async {
                          await context
                              .read<NotificationSettingsCubit>()
                              .toggleSetting('sms', null, val);
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Calculate master notification state based on all settings
  bool _calculateMasterNotification(NotificationSettingsData? settings) {
    if (settings == null) return false;

    // Check if all major settings are enabled
    final email = settings.email ?? false;
    final sms = settings.sms ?? false;
    final propertySearch =
        (settings.propertySearch?.match ?? false) ||
        (settings.propertySearch?.recommendations ?? false);
    final propertyWishlist = settings.propertyWishlist ?? false;
    final roommates =
        (settings.roommates?.match ?? false) ||
        (settings.roommates?.recommendations ?? false);
    final myStays =
        (settings.myStays?.payments ?? false) ||
        (settings.myStays?.rentDue ?? false) ||
        (settings.myStays?.maintenance ?? false);
    final myInvestment =
        (settings.myInvestment?.payments ?? false) ||
        (settings.myInvestment?.rentDue ?? false) ||
        (settings.myInvestment?.maintenance ?? false) ||
        (settings.myInvestment?.schedules ?? false);
    final calendar = settings.calendar ?? false;
    final myDetails = settings.myDetails ?? false;
    final chats =
        (settings.chats?.calls ?? false) ||
        (settings.chats?.message ?? false) ||
        (settings.chats?.schedules ?? false) ||
        (settings.chats?.support ?? false);

    // Master is true if at least some notifications are enabled
    return email ||
        sms ||
        propertySearch ||
        propertyWishlist ||
        roommates ||
        myStays ||
        myInvestment ||
        calendar ||
        myDetails ||
        chats;
  }

  /// Toggle all notifications on/off
  Future<void> _toggleAllNotifications(BuildContext context, bool value) async {
    final cubit = context.read<NotificationSettingsCubit>();
    final settings = cubit.state.settings;

    if (settings == null) return;
    await cubit.toggleSetting('notification', null, value);
    // // Toggle email and SMS first
    // if (settings.email != value) {
    //   cubit.toggleSetting('email', null, value);
    // }
    // if (settings.sms != value) {
    //   cubit.toggleSetting('sms', null, value);
    // }

    // // Toggle property search
    // if (settings.propertySearch != null) {
    //   if (settings.propertySearch!.match != value) {
    //     cubit.toggleSetting('property_search', 'match', value);
    //   }
    //   if (settings.propertySearch!.recommendations != value) {
    //     cubit.toggleSetting('property_search', 'recommendations', value);
    //   }
    // }

    // // Toggle property wishlist
    // if (settings.propertyWishlist != value) {
    //   cubit.toggleSetting('property_wishlist', null, value);
    // }

    // // Toggle roommates
    // if (settings.roommates != null) {
    //   if (settings.roommates!.match != value) {
    //     cubit.toggleSetting('roommates', 'match', value);
    //   }
    //   if (settings.roommates!.recommendations != value) {
    //     cubit.toggleSetting('roommates', 'recommendations', value);
    //   }
    // }

    // // Toggle my stays
    // if (settings.myStays != null) {
    //   if (settings.myStays!.payments != value) {
    //     cubit.toggleSetting('my_stays', 'payments', value);
    //   }
    //   if (settings.myStays!.rentDue != value) {
    //     cubit.toggleSetting('my_stays', 'rent_due', value);
    //   }
    //   if (settings.myStays!.maintenance != value) {
    //     cubit.toggleSetting('my_stays', 'maintenance', value);
    //   }
    // }

    // // Toggle my investment
    // if (settings.myInvestment != null) {
    //   if (settings.myInvestment!.payments != value) {
    //     cubit.toggleSetting('my_investment', 'payments', value);
    //   }
    //   if (settings.myInvestment!.rentDue != value) {
    //     cubit.toggleSetting('my_investment', 'rent_due', value);
    //   }
    //   if (settings.myInvestment!.maintenance != value) {
    //     cubit.toggleSetting('my_investment', 'maintenance', value);
    //   }
    //   if (settings.myInvestment!.schedules != value) {
    //     cubit.toggleSetting('my_investment', 'schedules', value);
    //   }
    // }

    // // Toggle calendar
    // if (settings.calendar != value) {
    //   cubit.toggleSetting('calendar', null, value);
    // }

    // // Toggle my details
    // if (settings.myDetails != value) {
    //   cubit.toggleSetting('my_details', null, value);
    // }

    // // Toggle chats
    // if (settings.chats != null) {
    //   if (settings.chats!.calls != value) {
    //     cubit.toggleSetting('chats', 'calls', value);
    //   }
    //   if (settings.chats!.message != value) {
    //     cubit.toggleSetting('chats', 'message', value);
    //   }
    //   if (settings.chats!.schedules != value) {
    //     cubit.toggleSetting('chats', 'schedules', value);
    //   }
    //   if (settings.chats!.support != value) {
    //     cubit.toggleSetting('chats', 'support', value);
    //   }
    // }
  }

  // Helper widget for the list items
  Widget _buildMenuItem(
    BuildContext context,
    String title,
    NotificationSettingsData? settings,
  ) {
    return InkWell(
      onTap: () {
        // Define data for specific pages here based on API settings
        List<NotificationOption> pageOptions = [];

        if (title == 'Property search') {
          pageOptions = [
            NotificationOption(
              title: AppLocalizations.of(context).notificationsMatch,
              subtitle: AppLocalizations.of(context).notificationsPropertySearchMatchSubtitle,
              value: settings?.propertySearch?.match ?? false,
            ),
            NotificationOption(
              title: AppLocalizations.of(context).notificationsRecommendations,
              subtitle: AppLocalizations.of(context).notificationsPropertySearchRecommendationsSubtitle,
              value: settings?.propertySearch?.recommendations ?? false,
            ),
          ];
        } else if (title == 'Property wishlist') {
          pageOptions = [
            NotificationOption(
              title: AppLocalizations.of(context).notificationsPropertyWishlist,
              subtitle: AppLocalizations.of(context).notificationsPropertyWishlistSubtitle,
              value: settings?.propertyWishlist ?? false,
            ),
          ];
        } else if (title == 'Roommates') {
          pageOptions = [
            NotificationOption(
              title: AppLocalizations.of(context).notificationsMatch,
              subtitle: AppLocalizations.of(context).notificationsRoommatesMatchSubtitle,
              value: settings?.roommates?.match ?? false,
            ),
            NotificationOption(
              title: AppLocalizations.of(context).notificationsRecommendations,
              subtitle: AppLocalizations.of(context).notificationsRoommatesRecommendationsSubtitle,
              value: settings?.roommates?.recommendations ?? false,
            ),
          ];
        } else if (title == 'My stays') {
          pageOptions = [
            NotificationOption(
              title: AppLocalizations.of(context).notificationsPayments,
              subtitle: AppLocalizations.of(context).notificationsPaymentsSubtitle,
              value: settings?.myStays?.payments ?? false,
            ),
            NotificationOption(
              title: AppLocalizations.of(context).notificationsRentDue,
              subtitle: AppLocalizations.of(context).notificationsMyStaysRentDueSubtitle,
              value: settings?.myStays?.rentDue ?? false,
            ),
            NotificationOption(
              title: AppLocalizations.of(context).notificationsMaintenance,
              subtitle: AppLocalizations.of(context).notificationsMaintenanceSubtitle,
              value: settings?.myStays?.maintenance ?? false,
            ),
          ];
        } else if (title == 'My investments') {
          pageOptions = [
            NotificationOption(
              title: AppLocalizations.of(context).notificationsPayments,
              subtitle: AppLocalizations.of(context).notificationsPaymentsSubtitle,
              value: settings?.myInvestment?.payments ?? false,
            ),
            NotificationOption(
              title: AppLocalizations.of(context).notificationsRentDue,
              subtitle: AppLocalizations.of(context).notificationsMyInvestmentRentDueSubtitle,
              value: settings?.myInvestment?.rentDue ?? false,
            ),
            NotificationOption(
              title: AppLocalizations.of(context).notificationsMaintenance,
              subtitle: AppLocalizations.of(context).notificationsMaintenanceSubtitle,
              value: settings?.myInvestment?.maintenance ?? false,
            ),
            NotificationOption(
              title: AppLocalizations.of(context).notificationsSchedules,
              subtitle: AppLocalizations.of(context).notificationsSchedulesSubtitle,
              value: settings?.myInvestment?.schedules ?? false,
            ),
          ];
        } else if (title == 'Calendar') {
          pageOptions = [
            NotificationOption(
              title: AppLocalizations.of(context).notificationsCalendar,
              subtitle: AppLocalizations.of(context).notificationsCalendarSubtitle,
              value: settings?.calendar ?? false,
            ),
          ];
        } else if (title == 'My details') {
          pageOptions = [
            NotificationOption(
              title: AppLocalizations.of(context).notificationsMyDetails,
              subtitle: AppLocalizations.of(context).notificationsMyDetailsSubtitle,
              value: settings?.myDetails ?? false,
            ),
          ];
        } else if (title == 'Chats') {
          pageOptions = [
            NotificationOption(
              title: AppLocalizations.of(context).notificationsCalls,
              subtitle: AppLocalizations.of(context).notificationsCallsSubtitle,
              value: settings?.chats?.calls ?? false,
            ),
            NotificationOption(
              title: AppLocalizations.of(context).notificationsMessage,
              subtitle: AppLocalizations.of(context).notificationsMessageSubtitle,
              value: settings?.chats?.message ?? false,
            ),

            NotificationOption(
              title: AppLocalizations.of(context).notificationsSupport,
              subtitle: AppLocalizations.of(context).notificationsSupportSubtitle,
              value: settings?.chats?.support ?? false,
            ),
          ];
        }
        // Default fallback if no options defined yet
        else {
          pageOptions = [
            NotificationOption(
              title: AppLocalizations.of(context).notificationsGeneralUpdates,
              subtitle: "Receive updates regarding $title.",
              value: false,
            ),
          ];
        }

        // Navigate to the Common Page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => CommonNotificationPage(
                  pageTitle: _localizedMenuTitle(context, title),
                  options: pageOptions,
                ),
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 20.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _localizedMenuTitle(context, title),
              style: AppTextStyleSU.regular18(AppColors.primaryColor),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.sp,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  // Maps the internal (comparison) menu key to its localized display label.
  String _localizedMenuTitle(BuildContext context, String title) {
    final l10n = AppLocalizations.of(context);
    switch (title) {
      case 'Property search':
        return l10n.notificationsPropertySearch;
      case 'Property wishlist':
        return l10n.notificationsPropertyWishlist;
      case 'Roommates':
        return l10n.notificationsRoommates;
      case 'My stays':
        return l10n.notificationsMyStays;
      case 'My investments':
        return l10n.notificationsMyInvestments;
      case 'Calendar':
        return l10n.notificationsCalendar;
      case 'My details':
        return l10n.notificationsMyDetails;
      case 'Chats':
        return l10n.notificationsChats;
      default:
        return title;
    }
  }

  // Helper widget for the bottom Email/SMS toggles
  Widget _buildBottomToggle(
    String label,
    bool value,
    Function(bool) onChanged,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTextStyleSU.regular18(AppColors.primaryColor)),
        const SizedBox(width: 12),
        _buildCustomSwitch(value: value, onChanged: onChanged),
      ],
    );
  }

  // Custom styled switch to match the UI design (Dark track, White thumb with tick)
  Widget _buildCustomSwitch({
    required bool value,
    required Function(bool) onChanged,
  }) {
    return SizedBox(
      width: 50, // Constrain width slightly to match compact iOS look
      child: Switch(
        value: value,
        onChanged: onChanged,
        // Colors
        activeThumbColor: AppColors.newPrimaryColor,
        activeTrackColor: AppColors.primaryBlurColor,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: Colors.grey.shade300,
        // Remove the border outline
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),

        // Logic for the icon inside the thumb
        trackOutlineWidth: WidgetStateProperty.all(0),
        thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
          if (states.contains(WidgetState.selected)) {
            return Icon(Icons.check, color: AppColors.textWhiteColor, size: 16);
          }
          return const Icon(Icons.circle, color: Colors.transparent, size: 16);
        }),
      ),
    );
  }
}
