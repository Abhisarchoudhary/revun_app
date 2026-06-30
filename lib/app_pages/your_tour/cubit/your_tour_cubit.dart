import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:revun/api/api_service/tour_and_task_services.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/identity_verification/widgets/tour_confirm_dialog_widget.dart';
import 'package:revun/app_pages/properties/widgets/location_permission_widget.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_state.dart';
import 'package:revun/app_pages/your_tour/widgets/time_adjusted_dialog_widget.dart';
import 'package:revun/app_pages/your_tour/widgets/verify_identity_dialog_widget.dart';
import 'package:revun/common_widget/cancel_confirm_dialog.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

class YourTourCubit extends Cubit<YourTourState> {
  YourTourCubit() : super(YourTourState.initial());

  selectTime(DateTime? time) =>
      emit(state.copyWith(runningLateSelectedTime: NullableValue(time)));

  updateTourDetail(Tour tour) => emit(state.copyWith(tour: tour));

  updateSelectedFilter(TourAndTaskFilter filter) =>
      emit(state.copyWith(selectedFilter: filter));

  Future<void> selectDate(BuildContext context) async {
    DateTime? date = await showCustomDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    emit(state.copyWith(selectedDate: NullableValue(date)));
    fetchTour();
  }

  Future<void> fetchTour({
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    if (token == null) {
      return;
    }
    emit(state.copyWith(isLoading: true));
    final response = await TourAndTaskServices.fetchTourAndTaskList(
      state.selectedDate,
      status,
      startDate,
      endDate,
    );
    if (response != null) {
      emit(state.copyWith(tourAndTaskResponse: response));
    }
    emit(state.copyWith(isLoading: false));
  }

  void cancelAnywayTap(
    String id,
    String propertyId,
    BuildContext context,
  ) async {
    // Close the first dialog
    Navigator.of(context).pop();

    // Store a BuildContext reference that will be available throughout the method
    final GlobalKey<State> dialogKey = GlobalKey<State>();

    // Show loading dialog with a key to safely access it later
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return PopScope(
          canPop: false,
          key: dialogKey,
          child: Center(child: CircularProgressIndicator(color: Colors.white)),
        );
      },
    );

    // Make API call
    final response = await TourAndTaskServices.cancelTour(id);

    // Safely close the loading dialog
    if (dialogKey.currentContext != null &&
        Navigator.of(dialogKey.currentContext!, rootNavigator: true).canPop()) {
      Navigator.of(dialogKey.currentContext!, rootNavigator: true).pop();
    }

    // Check response
    if (response?.data == null) {
      return;
    }

    // If the context is still valid, show the confirmation dialog
    await showDialog(
      context: NavigationService.context,
      builder:
          (dialogContext) => CancelConfirmDialog(
            tour: response!.data!,
            firstButtonTap: () {
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
                NavigationService.navigateTo(
                  AppRoutes.scheduleTourView,
                  arguments: ScheduleTourArguments(
                    useThreeStep: true,
                    tourId: id,
                    propertyId: propertyId,
                  ),
                );
              }
            },
            secondButtonTap: () {
              if (dialogContext.mounted) {
                NavigationService.navigateToAndRemoveAll(
                  AppRoutes.bottomNavigationBarView,
                );
              }
            },
          ),
    );
    fetchTour();
  }

  void resetFilterAndDate() {
    emit(
      state.copyWith(
        selectedFilter: TourAndTaskFilter.all,
        selectedDate: NullableValue(null),
      ),
    );
    fetchTour();
  }

  Future<void> confirmTour(Tour tour, BuildContext context) async {
    showDialog(
      context: context,
      builder:
          (context) =>
              Center(child: CircularProgressIndicator(color: Colors.white)),
    );
    final response = await TourAndTaskServices.confirmTour(tour.id!);
    Navigator.of(context).pop(); // Close the loading dialog
    if (response?.data == null) {
      return;
    }
    // showDialog(
    //   context: NavigationService.context,
    //   builder: (context) => TourConfirmDialogWidget(tour: tour),
    // );
    if (isUserFaceVerified) {
      // NavigationService.navigateToReplacementAndRemove(AppRoutes.scheduledTourWidgetView);
      showDialog(
        context: context,
        builder: (context) => TourConfirmDialogWidget(tour: tour),
      );
    } else {
      await showDialog(
        context: NavigationService.context,
        builder: (context) => VerifyIdentityDialogWidget(),
      );
    }
    fetchTour();
  }

  Future<void> runningLateTourUpdate(BuildContext context, Tour tour) async {
    showDialog(
      context: context,
      builder: (context) {
        return Center(child: CircularProgressIndicator(color: Colors.white));
      },
    );
    final response = await TourAndTaskServices.runningLateTourUpdate(
      tour.id!,
      state.runningLateSelectedTime!,
    );
    Navigator.of(context).pop(); // Close the loading dialog
    if (response?.data == null) {
      return;
    }
    // Submitted successfully — persist so the Running late button stays hidden
    // for this tour.
    if (tour.id != null) {
      await PreferencesManager.addRunningLateSubmittedTour(tour.id!);
    }
    await showDialog(
      context: NavigationService.context,
      builder:
          (context) => TimeAdjustedDialogWidget(
            newDateTime: state.runningLateSelectedTime!,
            tour: tour,
          ),
    );
    fetchTour();
  }

  Future<void> onCurrentLocationSelected() async {
    GoogleMapController? mapController = state.mapController;
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      // return null;
    }

    // Check location permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ShowAppMessage.showToast(
          "Location permission is denied",
          type: ToastType.error,
        );
        return; // Permission denied
      }
    }

    if (permission == LocationPermission.deniedForever) {
      showDialog(
        context: NavigationService.context,
        builder: (context) => LocationPermissionWidget(),
      ).then((value) async {
        LocationPermission newPermission = await Geolocator.checkPermission();
        if (newPermission == LocationPermission.whileInUse ||
            newPermission == LocationPermission.always) {
          onCurrentLocationSelected();
        }
      });
      return; // Permission permanently denied
    }
    // Get current position
    Position position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: LocationAccuracy.high),
    );
    mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(position.latitude, position.longitude),
        16,
      ),
    );
    emit(
      state.copyWith(
        currentLocation: LatLng(position.latitude, position.longitude),
        isLocationEnabled: true,
      ),
    );
  }

  void resetCurrentLocation(CameraPosition position) {
    if (state.currentLocation != null &&
        state.currentLocation!.latitude.toStringAsFixed(5) ==
            position.target.latitude.toStringAsFixed(5) &&
        state.currentLocation!.longitude.toStringAsFixed(5) ==
            position.target.longitude.toStringAsFixed(5)) {
      emit(state.copyWith(isLocationEnabled: true));
      return;
    }
    emit(state.copyWith(isLocationEnabled: false));
  }

  void setMapController(GoogleMapController mapController) {
    emit(state.copyWith(mapController: mapController));
  }

  void selectTourMarker(Tour? tour) {
    emit(state.copyWith(selectedTour: NullableValue(tour)));
  }

  Future<void> updateMapMarkers() async {
    final tourAndTaskResponse = state.tourAndTaskResponse;
    print("tourAndTaskResponse ==> ${tourAndTaskResponse}");
    if (tourAndTaskResponse == null) {
      return;
    }
    final mapController = state.mapController;
    if (mapController == null) {
      return;
    }
    Set<Marker> markers = {};
    for (var tour in tourAndTaskResponse.data?.tours ?? <Tour>[]) {
      if (tour.property?.latitude != null && tour.property?.longitude != null) {
        Color markerBorderColor() {
          switch (tour.propertyScheduleStatus) {
            case PropertyScheduleStatus.pending:
              return AppColors.newSurfaceColor.withValues(alpha: 0.3);
            case PropertyScheduleStatus.confirmed:
              return AppColors.verifyColor.withValues(alpha: 0.64);
            case PropertyScheduleStatus.cancelled:
              return AppColors.errorColor.withValues(alpha: 0.64);
            case PropertyScheduleStatus.completed:
            case PropertyScheduleStatus.started:
              return AppColors.textWhiteColor;
          }
        }

        final isCompleted =
            tour.propertyScheduleStatus == PropertyScheduleStatus.completed;

        var icon = await Container(
          clipBehavior: Clip.hardEdge,
          height: 50.h,
          width: 50.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image:
                  (tour.property?.thumbnailImage != null)
                      ? NetworkImage(tour.property!.thumbnailImage!)
                      : AssetImage(ImagePath.tourTempImage1) as ImageProvider,
              fit: BoxFit.cover,
              colorFilter:
                  isCompleted
                      ? const ColorFilter.mode(
                        Color(0x99000000),
                        BlendMode.darken,
                      )
                      : null,
            ),
            border: Border.all(color: markerBorderColor(), width: 3.w),
          ),
          child:
              isCompleted
                  ? Center(
                    child: SvgIcon(
                      assetPath: ImagePath.whiteCheckIcon,
                      height: 16.h,
                      width: 16.w,
                      color: Colors.white,
                    ),
                  )
                  : null,
        ).toBitmapDescriptor(
          logicalSize: const Size(100, 100),
          imageSize: const Size(300, 300),
        );
        markers.add(
          Marker(
            markerId: MarkerId(tour.id!),
            position: LatLng(
              double.parse(tour.property!.latitude!),
              double.parse(tour.property!.longitude!),
            ),
            icon: icon,
            onTap: () => selectTourMarker(tour),
          ),
        );
      }
    }
    emit(state.copyWith(mapMarkers: markers));
  }
}
