import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/utils/image_path.dart';

enum TourAndTaskFilter {
  all('All', ImagePath.filterAll),
  scheduled('Scheduled', ImagePath.filterScheduled),
  // confirmed('Confirmed', ImagePath.filterConfirmed),
  completed('Completed', ImagePath.filterCompleted),
  canceled('Canceled', ImagePath.filterCanceled);

  final String displayName;
  final String imagePath;
  const TourAndTaskFilter(this.displayName, this.imagePath);
}

class YourTourState {
  // For Running Late Time Slot
  final DateTime? runningLateSelectedTime;

  // For Filter
  final TourAndTaskFilter selectedFilter;

  // For Calendar
  final DateTime? selectedDate;

  // Tour And Task List Response
  final TourAndTaskResponse? tourAndTaskResponse;
  final bool isLoading;

  final LatLng? currentLocation;
  final bool isLocationEnabled;
  final GoogleMapController? mapController;
  final Set<Marker> mapMarkers;
  final Tour? tour;
  final Tour? selectedTour;
  const YourTourState({
    this.runningLateSelectedTime,
    this.selectedFilter = TourAndTaskFilter.all,
    this.selectedDate,
    this.tourAndTaskResponse,
    this.isLoading = false,
    this.currentLocation,
    this.isLocationEnabled = false,
    this.mapController,
    this.mapMarkers = const {},
    this.tour,
    this.selectedTour,
  });

  factory YourTourState.initial() {
    return YourTourState(
      selectedFilter: TourAndTaskFilter.all,
      selectedDate: DateTime.now(),
    );
  }

  YourTourState copyWith({
    TourAndTaskFilter? selectedFilter,
    NullableValue<DateTime>? selectedDate,
    bool? isCalendarVisible,
    TourAndTaskResponse? tourAndTaskResponse,
    bool? isLoading,
    NullableValue<DateTime>? runningLateSelectedTime,
    LatLng? currentLocation,
    bool? isLocationEnabled,
    GoogleMapController? mapController,
    Set<Marker>? mapMarkers,
    Tour? tour,
    NullableValue<Tour>? selectedTour,
  }) {
    return YourTourState(
      runningLateSelectedTime:
      runningLateSelectedTime != null
          ? runningLateSelectedTime.value
          : this.runningLateSelectedTime,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      selectedDate:
      selectedDate != null ? selectedDate.value : this.selectedDate,
      tourAndTaskResponse: tourAndTaskResponse ?? this.tourAndTaskResponse,
      isLoading: isLoading ?? this.isLoading,
      currentLocation: currentLocation ?? this.currentLocation,
      isLocationEnabled: isLocationEnabled ?? this.isLocationEnabled,
      mapController: mapController ?? this.mapController,
      mapMarkers: mapMarkers ?? this.mapMarkers,
      tour: tour ?? this.tour,
      selectedTour:
          selectedTour != null ? selectedTour.value : this.selectedTour,
    );
  }
}