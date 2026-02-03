part of '../add_property_state.dart';

class TourSettingState {
  final PropertyAssessmentType? propertyAssessmentType;
  final List<TourScheduleDayTime>? tourScheduleDayTimes;

  TourSettingState({this.propertyAssessmentType, this.tourScheduleDayTimes});

  factory TourSettingState.initial() {
    return TourSettingState(
      tourScheduleDayTimes: [
        TourScheduleDayTime(day: 'MON'),
        TourScheduleDayTime(day: 'TUE'),
        TourScheduleDayTime(day: 'WED'),
        TourScheduleDayTime(day: 'THU'),
        TourScheduleDayTime(day: 'FRI'),
        TourScheduleDayTime(day: 'SAT'),
        TourScheduleDayTime(day: 'SUN'),
      ],
      propertyAssessmentType: PropertyAssessmentType.hireAPro,
    );
  }

  TourSettingState copyWith({
    NullableValue<PropertyAssessmentType>? propertyAssessmentType,
    List<TourScheduleDayTime>? tourScheduleDayTimes,
  }) {
    return TourSettingState(
      propertyAssessmentType:
          propertyAssessmentType != null
              ? propertyAssessmentType.value
              : this.propertyAssessmentType,
      tourScheduleDayTimes: tourScheduleDayTimes ?? this.tourScheduleDayTimes,
    );
  }
}

class TourScheduleDayTime {
  final String day;
  bool isSelected;
  String? openTime;
  String? closeTime;

  TourScheduleDayTime({
    required this.day,
    this.isSelected = true,
    this.openTime = "09:00 AM",
    this.closeTime = "09:00 PM",
  });
}

const List<String> tourTimeSlots = [
  '09:00 AM',
  '09:30 AM',
  '10:00 AM',
  '10:30 AM',
  '11:00 AM',
  '11:30 AM',
  '12:00 PM',
  '12:30 PM',
  '01:00 PM',
  '01:30 PM',
  '02:00 PM',
  '02:30 PM',
  '03:00 PM',
  '03:30 PM',
  '04:00 PM',
  '04:30 PM',
  '05:00 PM',
  '05:30 PM',
  '06:00 PM',
  '06:30 PM',
  '07:00 PM',
  '07:30 PM',
  '08:00 PM',
  '08:30 PM',
  '09:00 PM',
];
