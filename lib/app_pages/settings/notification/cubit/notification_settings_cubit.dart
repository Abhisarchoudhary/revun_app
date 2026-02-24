import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/settings_service.dart';
import 'package:rypm_app/app_pages/settings/notification/cubit/notification_settings_state.dart';
import 'package:rypm_app/models/settings/notification.dart';

class NotificationSettingsCubit extends Cubit<NotificationSettingsState> {
  NotificationSettingsCubit() : super(NotificationSettingsState());

  /// Fetch notification settings from API
  Future<void> fetchSettings() async {
    try {
      emit(state.copyWith(isLoading: true, errorMessage: null));

      final response = await SettingsService.getSettings();

      if (response != null && response.success == true) {
        emit(
          state.copyWith(
            settings: response.data,
            isLoading: false,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Failed to fetch notification settings',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Error fetching notification settings: $e',
        ),
      );
    }
  }

  /// Toggle a notification setting with optimistic update
  /// [category] can be: 'sms', 'email', 'property_search', 'property_wishlist',
  /// 'roommates', 'my_stays', 'my_investment', 'calendar', 'my_details', 'chats'
  /// [key] is the nested key for complex objects (e.g., 'match', 'recommendations', 'payments', etc.)
  /// [value] is the new boolean value
  Future<void> toggleSetting(String category, String? key, bool value) async {
    // Store the previous state for rollback
    final previousSettings = state.settings;
    final previousData = previousSettings?.toJson();

    try {
      // Optimistically update the local state
      // final updatedSettings = _updateSettingLocally(
      //   previousSettings,
      //   category,
      //   key,
      //   value,
      // );

      // emit(
      //   state.copyWith(
      //     settings: updatedSettings,
      //     errorMessage: null,
      //   ),
      // );

      // Build the partial update payload for PATCH request
      final updatePayload = _buildUpdatePayload(category, key, value);

      // Call the API
      final response = await SettingsService.updateSettings(updatePayload);

      if (response != null && response.success == true) {
        // Update with the response from server
        emit(
          state.copyWith(
            settings: response.data,
            isLoading: false,
            errorMessage: null,
          ),
        );
      } else {
        // Revert to previous state on error
        if (previousData != null) {
          final revertedSettings = NotificationSettingsData.fromJson(
            previousData,
          );
          emit(
            state.copyWith(
              settings: revertedSettings,
              isLoading: false,
              errorMessage: 'Failed to update notification setting',
            ),
          );
        } else {
          emit(
            state.copyWith(
              isLoading: false,
              errorMessage: 'Failed to update notification setting',
            ),
          );
        }
      }
    } catch (e) {
      // Revert to previous state on error
      if (previousSettings != null) {
        emit(
          state.copyWith(
            settings: previousSettings,
            isLoading: false,
            errorMessage: 'Error updating notification setting: $e',
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Error updating notification setting: $e',
          ),
        );
      }
    }
  }

  /// Update the local state optimistically
  NotificationSettingsData _updateSettingLocally(
    NotificationSettingsData? currentSettings,
    String category,
    String? key,
    bool value,
  ) {
    // Create a copy of current settings or initialize new one
    final settings =
        currentSettings != null
            ? NotificationSettingsData(
              sms: currentSettings.sms,
              email: currentSettings.email,
              propertySearch:
                  currentSettings.propertySearch != null
                      ? PropertySearchSettings(
                        match: currentSettings.propertySearch!.match,
                        recommendations:
                            currentSettings.propertySearch!.recommendations,
                      )
                      : null,
              propertyWishlist: currentSettings.propertyWishlist,
              roommates:
                  currentSettings.roommates != null
                      ? RoommatesSettings(
                        match: currentSettings.roommates!.match,
                        recommendations:
                            currentSettings.roommates!.recommendations,
                      )
                      : null,
              myStays:
                  currentSettings.myStays != null
                      ? MyStaysSettings(
                        payments: currentSettings.myStays!.payments,
                        rentDue: currentSettings.myStays!.rentDue,
                        maintenance: currentSettings.myStays!.maintenance,
                      )
                      : null,
              myInvestment:
                  currentSettings.myInvestment != null
                      ? MyInvestmentSettings(
                        payments: currentSettings.myInvestment!.payments,
                        rentDue: currentSettings.myInvestment!.rentDue,
                        maintenance: currentSettings.myInvestment!.maintenance,
                        schedules: currentSettings.myInvestment!.schedules,
                      )
                      : null,
              calendar: currentSettings.calendar,
              myDetails: currentSettings.myDetails,
              chats:
                  currentSettings.chats != null
                      ? ChatSettings(
                        calls: currentSettings.chats!.calls,
                        message: currentSettings.chats!.message,
                        schedules: currentSettings.chats!.schedules,
                        support: currentSettings.chats!.support,
                      )
                      : null,
            )
            : NotificationSettingsData();

    // Update the appropriate field
    switch (category) {
      case 'notification':
        return NotificationSettingsData(
          notification: value,
          sms: settings.sms,
          email: settings.email,
          propertySearch: settings.propertySearch,
          propertyWishlist: settings.propertyWishlist,
          roommates: settings.roommates,
          myStays: settings.myStays,
          myInvestment: settings.myInvestment,
          calendar: settings.calendar,
          myDetails: settings.myDetails,
          chats: settings.chats,
        );
      case 'sms':
        return NotificationSettingsData(
          sms: value,
          email: settings.email,
          propertySearch: settings.propertySearch,
          propertyWishlist: settings.propertyWishlist,
          roommates: settings.roommates,
          myStays: settings.myStays,
          myInvestment: settings.myInvestment,
          calendar: settings.calendar,
          myDetails: settings.myDetails,
          chats: settings.chats,
        );
      case 'email':
        return NotificationSettingsData(
          sms: settings.sms,
          email: value,
          propertySearch: settings.propertySearch,
          propertyWishlist: settings.propertyWishlist,
          roommates: settings.roommates,
          myStays: settings.myStays,
          myInvestment: settings.myInvestment,
          calendar: settings.calendar,
          myDetails: settings.myDetails,
          chats: settings.chats,
        );
      case 'property_search':
        if (key == 'match') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: PropertySearchSettings(
              match: value,
              recommendations: settings.propertySearch?.recommendations,
            ),
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: settings.myStays,
            myInvestment: settings.myInvestment,
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: settings.chats,
          );
        } else if (key == 'recommendations') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: PropertySearchSettings(
              match: settings.propertySearch?.match,
              recommendations: value,
            ),
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: settings.myStays,
            myInvestment: settings.myInvestment,
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: settings.chats,
          );
        }
        break;
      case 'property_wishlist':
        return NotificationSettingsData(
          sms: settings.sms,
          email: settings.email,
          propertySearch: settings.propertySearch,
          propertyWishlist: value,
          roommates: settings.roommates,
          myStays: settings.myStays,
          myInvestment: settings.myInvestment,
          calendar: settings.calendar,
          myDetails: settings.myDetails,
          chats: settings.chats,
        );
      case 'roommates':
        if (key == 'match') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: RoommatesSettings(
              match: value,
              recommendations: settings.roommates?.recommendations,
            ),
            myStays: settings.myStays,
            myInvestment: settings.myInvestment,
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: settings.chats,
          );
        } else if (key == 'recommendations') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: RoommatesSettings(
              match: settings.roommates?.match,
              recommendations: value,
            ),
            myStays: settings.myStays,
            myInvestment: settings.myInvestment,
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: settings.chats,
          );
        }
        break;
      case 'my_stays':
        if (key == 'payments') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: MyStaysSettings(
              payments: value,
              rentDue: settings.myStays?.rentDue,
              maintenance: settings.myStays?.maintenance,
            ),
            myInvestment: settings.myInvestment,
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: settings.chats,
          );
        } else if (key == 'rent_due') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: MyStaysSettings(
              payments: settings.myStays?.payments,
              rentDue: value,
              maintenance: settings.myStays?.maintenance,
            ),
            myInvestment: settings.myInvestment,
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: settings.chats,
          );
        } else if (key == 'maintenance') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: MyStaysSettings(
              payments: settings.myStays?.payments,
              rentDue: settings.myStays?.rentDue,
              maintenance: value,
            ),
            myInvestment: settings.myInvestment,
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: settings.chats,
          );
        }
        break;
      case 'my_investment':
        if (key == 'payments') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: settings.myStays,
            myInvestment: MyInvestmentSettings(
              payments: value,
              rentDue: settings.myInvestment?.rentDue,
              maintenance: settings.myInvestment?.maintenance,
              schedules: settings.myInvestment?.schedules,
            ),
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: settings.chats,
          );
        } else if (key == 'rent_due') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: settings.myStays,
            myInvestment: MyInvestmentSettings(
              payments: settings.myInvestment?.payments,
              rentDue: value,
              maintenance: settings.myInvestment?.maintenance,
              schedules: settings.myInvestment?.schedules,
            ),
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: settings.chats,
          );
        } else if (key == 'maintenance') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: settings.myStays,
            myInvestment: MyInvestmentSettings(
              payments: settings.myInvestment?.payments,
              rentDue: settings.myInvestment?.rentDue,
              maintenance: value,
              schedules: settings.myInvestment?.schedules,
            ),
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: settings.chats,
          );
        } else if (key == 'schedules') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: settings.myStays,
            myInvestment: MyInvestmentSettings(
              payments: settings.myInvestment?.payments,
              rentDue: settings.myInvestment?.rentDue,
              maintenance: settings.myInvestment?.maintenance,
              schedules: value,
            ),
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: settings.chats,
          );
        }
        break;
      case 'calendar':
        return NotificationSettingsData(
          sms: settings.sms,
          email: settings.email,
          propertySearch: settings.propertySearch,
          propertyWishlist: settings.propertyWishlist,
          roommates: settings.roommates,
          myStays: settings.myStays,
          myInvestment: settings.myInvestment,
          calendar: value,
          myDetails: settings.myDetails,
          chats: settings.chats,
        );
      case 'my_details':
        return NotificationSettingsData(
          sms: settings.sms,
          email: settings.email,
          propertySearch: settings.propertySearch,
          propertyWishlist: settings.propertyWishlist,
          roommates: settings.roommates,
          myStays: settings.myStays,
          myInvestment: settings.myInvestment,
          calendar: settings.calendar,
          myDetails: value,
          chats: settings.chats,
        );
      case 'chats':
        if (key == 'calls') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: settings.myStays,
            myInvestment: settings.myInvestment,
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: ChatSettings(
              calls: value,
              message: settings.chats?.message,
              schedules: settings.chats?.schedules,
              support: settings.chats?.support,
            ),
          );
        } else if (key == 'message') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: settings.myStays,
            myInvestment: settings.myInvestment,
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: ChatSettings(
              calls: settings.chats?.calls,
              message: value,
              schedules: settings.chats?.schedules,
              support: settings.chats?.support,
            ),
          );
        } else if (key == 'schedules') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: settings.myStays,
            myInvestment: settings.myInvestment,
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: ChatSettings(
              calls: settings.chats?.calls,
              message: settings.chats?.message,
              schedules: value,
              support: settings.chats?.support,
            ),
          );
        } else if (key == 'support') {
          return NotificationSettingsData(
            sms: settings.sms,
            email: settings.email,
            propertySearch: settings.propertySearch,
            propertyWishlist: settings.propertyWishlist,
            roommates: settings.roommates,
            myStays: settings.myStays,
            myInvestment: settings.myInvestment,
            calendar: settings.calendar,
            myDetails: settings.myDetails,
            chats: ChatSettings(
              calls: settings.chats?.calls,
              message: settings.chats?.message,
              schedules: settings.chats?.schedules,
              support: value,
            ),
          );
        }
        break;
    }

    // Return unchanged if category/key not recognized
    return settings;
  }

  /// Build the partial update payload for PATCH request
  Map<String, dynamic> _buildUpdatePayload(
    String category,
    String? key,
    bool value,
  ) {
    final payload = <String, dynamic>{};

    switch (category) {
      case 'notification':
        payload['notification'] = value;
        break;
      case 'sms':
        payload['sms'] = value;
        break;
      case 'email':
        payload['email'] = value;
        break;
      case 'property_search':
        payload['property_search'] = {key: value};
        break;
      case 'property_wishlist':
        payload['property_wishlist'] = value;
        break;
      case 'roommates':
        payload['roommates'] = {key: value};
        break;
      case 'my_stays':
        payload['my_stays'] = {key: value};
        break;
      case 'my_investment':
        payload['my_investment'] = {key: value};
        break;
      case 'calendar':
        payload['calendar'] = value;
        break;
      case 'my_details':
        payload['my_details'] = value;
        break;
      case 'chats':
        payload['chats'] = {key: value};
        break;
    }

    return payload;
  }
}
