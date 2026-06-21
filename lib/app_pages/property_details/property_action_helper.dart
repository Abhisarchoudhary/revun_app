import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/app_pages/auth/model/request_models/signup_model.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/app_pages/property_details/cubit/property_detail_cubit.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:revun/common_widget/app_dialog_loader.dart';
import 'package:revun/models/reserve/reserve_request.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/navigation.dart';

/// Shared entry points for the property Reserve / Schedule-tour flows so screens
/// other than Property Details (e.g. the Reels feed) trigger the exact same
/// behaviour: login/signup gating, then the reserve or schedule-tour journey.
class PropertyActionHelper {
  const PropertyActionHelper._();

  /// Starts the Schedule-tour flow for [propertyId].
  static void scheduleTour(BuildContext context, {required String propertyId}) {
    if (propertyId.isEmpty) return;
    NavigationService.navigateTo(
      AppRoutes.scheduleTourView,
      arguments: ScheduleTourArguments(propertyId: propertyId),
    );
  }

  /// Starts the Reserve flow for [propertyId], mirroring the Property Details
  /// bottom bar: redirect to login / sign-up when needed, otherwise create the
  /// reservation and open the reserve role-selection screen.
  ///
  /// [openingPage] control where the auth flow returns to, so
  /// each calling screen (Property Details, Reels, …) can route back to itself.
  static Future<void> reserve(
    BuildContext context, {
    required String propertyId,
    String openingPage = AppRoutes.propertyDetailsView,
  }) async {
    if (propertyId.isEmpty) return;

    // Not logged in → login.
    if (token == null) {
      NavigationService.navigateTo(
        AppRoutes.loginView,
        arguments: {"isFromScheduleTour": true, "openingPage": openingPage},
      );
      return;
    }

    final authCubit = context.read<AuthCubit>();
    final authState = authCubit.state;
    final firstName = authState.userData?.firstName;

    // Logged in but incomplete profile → sign-up.
    if (firstName == null || firstName.isEmpty) {
      final model = SignUpModel(
        firstName: authState.userData?.firstName,
        lastName: authState.userData?.lastName,
        email: authState.userData?.email,
        countryCode: authState.userData?.countryCode,
        platform: Platform.isAndroid ? 'android' : 'ios',
        phoneNumber: authState.userData?.phoneNumber,
        authType: AuthType.loginWithMobile.name,
      );
      authCubit.init(
        args: {"isFromScheduleTour": true, "openingPage": openingPage},
      );
      authCubit.setSignUpModel(model);
      authCubit.onEmailChanged(authState.userData?.email ?? '');
      authCubit.isVerifiedEmail(authState.userData!.isEmailVerified!);
      authCubit.onPhoneChanged(
        authState.userData?.phoneNumber ?? '',
        isButtonEnabled: !authState.userData!.isPhoneVerified!,
        showError: '',
        countryCode: authState.userData?.countryCode ?? '+1',
        countryISOCode: authState.userData?.countryISOCode ?? 'CA',
      );
      authCubit.isVerifiedPhone(authState.userData!.isPhoneVerified!);
      NavigationService.navigateTo(
        AppRoutes.signUpView,
        arguments: {"openingPage": openingPage},
      );
      return;
    }

    await _reserveAndNavigate(context, propertyId: propertyId);
  }

  static Future<void> _reserveAndNavigate(
    BuildContext context, {
    required String propertyId,
  }) async {
    final propertyCubit = context.read<PropertyDetailCubit>();

    // Reserve hits the network (property load + reserve creation), so block the
    // UI with a loader until it's done. try/finally guarantees it's dismissed.
    // White Cupertino spinner so it stays visible on the dark dialog barrier
    // (the default AppLoader uses dark-navy and disappears against it).
    AppDialogLoader.show(
      child: const Center(
        child: CupertinoActivityIndicator(
          radius: 18,
          color: AppColors.textWhiteColor,
        ),
      ),
    );
    try {
      // The reserve role-selection screen re-reads the property id + owner id
      // from PropertyDetailCubit, so make sure this property is loaded first.
      // Skip when it's already the loaded property (e.g. on Property Details) to
      // avoid a redundant fetch that would flash the screen back to loading.
      final loaded = propertyCubit.state.propertyDetailsModel?.data;
      if (loaded?.id != propertyId) {
        await propertyCubit.loadProperty(propertyId);
        if (!context.mounted) return;
      }

      final tenantId = context.read<AuthCubit>().state.userData?.id;
      // Pull whatever the loaded property already knows so the initial reserve
      // POST isn't all-null: owner, asking rent, and an offer deadline 48h out.
      final property = propertyCubit.state.propertyDetailsModel?.data;
      final ownerId = property?.ownerId;
      final response = await MyStaysService.reserve(
        ReserveRequest(
          tenantId: tenantId,
          propertyId: propertyId,
          ownerId: ownerId,
          monthlyRent: property?.price,
          moveInDate: property?.availableDate,
          offerDeadline: DateTime.now().add(const Duration(hours: 48)),
        ),
      );
      if (!context.mounted) return;

      final tenantStayId = response?['data']?['id'] as String?;
      context.read<ReserveCubit>().start(
        tenantId: tenantId,
        propertyId: propertyId,
        ownerId: ownerId,
        tenantStayId: tenantStayId,
      );
    } finally {
      await AppDialogLoader.hide();
    }

    NavigationService.navigateTo(AppRoutes.reserveRoleSelectionView);
  }
}
