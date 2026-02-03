import 'package:rypm_app/utils/image_path.dart';

enum EventType {
  inPerson('In Person', ImagePath.personIcon),
  phoneCall('Phone Call', ImagePath.callIcon),
  videoChat('Video Chat', ImagePath.virtualIcon);

  final String displayName;
  final String assetPath;
  const EventType(this.displayName, this.assetPath);
}

class AddEventState {
  final EventType selectedEventType;
  final String? selectedEvent;
  final List<String>? eventList;
  final String? selectedLocation;
  final List<String>? locationList;
  final DateTime? selectedDate;
  final DateTime? selectedTimeSlot;
  final List<DateTime>? availableTimeSlots;
  final bool? conformationDialogShown;
  final bool? allSetDialogShown;
  final bool? changeOfPlanDialogShown;

  const AddEventState({
    this.selectedEventType = EventType.inPerson,
    this.selectedEvent,
    this.eventList,
    this.selectedLocation,
    this.locationList,
    this.selectedDate,
    this.selectedTimeSlot,
    this.availableTimeSlots,
    this.conformationDialogShown,
    this.allSetDialogShown,
    this.changeOfPlanDialogShown,
  });

  AddEventState copyWith({
    EventType? selectedEventType,
    String? selectedEvent,
    List<String>? eventList,
    String? selectedLocation,
    List<String>? locationList,
    DateTime? selectedDate,
    DateTime? selectedTimeSlot,
    List<DateTime>? availableTimeSlots,
    bool? conformationDialogShown,
    bool? allSetDialogShown,
    bool? changeOfPlanDialogShown,
  }) {
    return AddEventState(
      selectedEventType: selectedEventType ?? this.selectedEventType,
      selectedEvent: selectedEvent ?? this.selectedEvent,
      eventList: eventList ?? this.eventList,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      locationList: locationList ?? this.locationList,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTimeSlot: selectedTimeSlot ?? this.selectedTimeSlot,
      availableTimeSlots: availableTimeSlots ?? this.availableTimeSlots,
      conformationDialogShown:
          conformationDialogShown ?? this.conformationDialogShown,
      allSetDialogShown: allSetDialogShown ?? this.allSetDialogShown,
      changeOfPlanDialogShown:
          changeOfPlanDialogShown ?? this.changeOfPlanDialogShown,
    );
  }
}
