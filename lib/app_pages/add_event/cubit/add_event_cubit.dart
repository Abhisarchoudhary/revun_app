import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/add_event/cubit/add_event_state.dart';

class AddEventCubit extends Cubit<AddEventState> {
  AddEventCubit() : super(const AddEventState());

  void init() {
    emit(
      AddEventState(
        eventList: [
          '-none-',
          'Assessment',
          'Demo',
          'Key Pickup + SAF Signing',
          'Media (Photos & Virtual Tour)',
          'Work Order - Service Call',
          'Legal - LTB Hearing',
          'Owner Meeting - Office',
        ],
        locationList: [
          '-none-',
          'Assessment',
          'Demo',
          'Key Pickup + SAF Signing',
          'Media (Photos & Virtual Tour)',
          'Work Order - Service Call',
          'Legal - LTB Hearing',
          'Owner Meeting - Office',
        ],
        selectedDate: null,
        selectedTimeSlot: null,
        availableTimeSlots: [],
        selectedEvent: null,
        selectedEventType: EventType.inPerson,
        selectedLocation: null,
      ),
    );
  }

  void selectEventType(EventType eventType) {
    emit(state.copyWith(selectedEventType: eventType));
  }

  void selectEvent(String value) {
    emit(state.copyWith(selectedEvent: value));
  }

  void updateSelectedDate(DateTime date) {
    emit(state.copyWith(selectedDate: date));
    final availableTimeSlots = List.generate(
      8,
      (index) => DateTime(
        date.year,
        date.month,
        date.day,
        9 + index,
        index % 2 == 0 ? 0 : 30,
      ),
    );
    emit(state.copyWith(availableTimeSlots: availableTimeSlots));
  }

  void selectTimeSlot(DateTime? timeSlot) {
    emit(state.copyWith(selectedTimeSlot: timeSlot));
  }

  void selectLocation(String value) {
    emit(state.copyWith(selectedLocation: value));
  }

  void addEvent() {
    emit(state.copyWith(conformationDialogShown: true));
  }

  void closeConformationDialog() {
    emit(state.copyWith(conformationDialogShown: false));
  }

  void confirmAddEvent() {
    emit(state.copyWith(conformationDialogShown: false));
    emit(state.copyWith(allSetDialogShown: true));
  }

  void closeAllSetDialog(BuildContext context) {
    emit(state.copyWith(allSetDialogShown: false));
    Navigator.of(context).pop();
  }

  void closeAllSetDialogAndNavigateBack() {
    emit(state.copyWith(allSetDialogShown: false));
    // This will be handled by navigation in the UI layer
  }

  void openChangeOfPlanDialog() {
    emit(state.copyWith(allSetDialogShown: false));
    emit(state.copyWith(changeOfPlanDialogShown: true));
  }

  void closeChangeOfPlanDialog() {
    emit(state.copyWith(changeOfPlanDialogShown: false));
  }

  void cancelAnyway(BuildContext context) {
    emit(state.copyWith(changeOfPlanDialogShown: false));
    Navigator.of(context).pop(); // Close the dialog
    // Add logic to cancel the event here if needed
  }

  void rescheduleEvent() {
    emit(state.copyWith(changeOfPlanDialogShown: false));
    // Add logic to reschedule the event here if needed
    // For example, reset form data or navigate to reschedule screen
  }
}
