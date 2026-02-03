part of 'add_property_state.dart';

enum PropertyType {
  room(displayName: "Room", imagePath: ImagePath.room, value: "Room"),
  detachedHouse(
    displayName: "Detached House",
    imagePath: ImagePath.detachedHouse,
    value: "Detached House",
  ),
  semiDetachedHome(
    displayName: "Semi-Detached Home",
    imagePath: ImagePath.semiDetachedHouse,
    value: "Semi-Detached House",
  ),
  townhouse(
    displayName: "Townhouse",
    imagePath: ImagePath.townHouse,
    value: "Town House",
  ),
  coachHome(
    displayName: "Laneway/ Coach Home",
    imagePath: ImagePath.coachHome,
    value: "Lane Way/Coach House",
  ),
  fourplex(
    displayName: "Duplex / Triplex / Fourplex Unit",
    imagePath: ImagePath.fourPlexUnit,
    value: "Duplex/Triplex/Fourplex Units",
  ),
  condominium(
    displayName: "Condominium",
    imagePath: ImagePath.condominium,
    value: "Condominium",
  ),
  apartment(
    displayName: "Apartment Building",
    imagePath: ImagePath.apartment,
    value: "Apartment Building",
  );

  final String displayName;
  final String value;
  final String imagePath;

  const PropertyType({
    required this.displayName,
    required this.imagePath,
    required this.value,
  });
}

enum PartOfHouse {
  fullHouse(displayName: "Full House", imagePath: ImagePath.detachedHouse),
  aboveGround(displayName: "Above Ground", imagePath: ImagePath.upperUnit),
  basement(displayName: "Basement", imagePath: ImagePath.basement);

  final String displayName;
  final String imagePath;

  const PartOfHouse({required this.displayName, required this.imagePath});
}

List<String> numbersOfBedrooms = [
  "1",
  "1 + Den",
  "2",
  "2 + Den",
  "3",
  "3 + Den",
  "4",
  "4 + Den",
  "5",
  "5 + Den",
  "6",
  "6 + Den",
  "7",
  "7 + Den",
  "8",
  "8 + Den",
  "9",
  "9 + Den",
  "10",
  "10 + Den",
];

List<String> listOfParking = [
  "1",
  "2",
  "3",
  "4",
  "5",
  "6",
  "7",
  "8",
  "9",
  "10",
];

enum PropertyAssessmentType {
  hireAPro,
  doItYourSelf;

  String get displayName {
    switch (this) {
      case PropertyAssessmentType.hireAPro:
        return "Hire A Pro";
      case PropertyAssessmentType.doItYourSelf:
        return "Do It Yourself";
    }
  }
}

enum OwnerAvailableOrNot { yes, no }

enum KeyLocation {
  lockbox(displayName: "Lockbox"),
  doorCode(displayName: "Door Code"),
  frontDesk(displayName: "Front Desk");

  final String displayName;
  const KeyLocation({required this.displayName});
}

enum PropertyStatus { occupied, vacant }

enum OccupantType { owner, tenant }

enum NoticePeriod {
  oneHour(displayName: "1 hour"),
  threeHours(displayName: "3 hours"),
  sixHours(displayName: "6 hours"),
  twelveHours(displayName: "12 hours"),
  twentyFourHours(displayName: "24 hours"),
  noNoticeRequired(displayName: "No notice required");

  final String displayName;
  const NoticePeriod({required this.displayName});
}

enum AddMoreDetails { fillNow, finishLater }

/// Enum to track the current step in the detailed info flow
/// Used by PageStepNavigator to show progress
enum DetailedInfoStep {
  livingRoom(displayName: 'Living Room'),
  kitchen(displayName: 'Kitchen'),
  bedroom(displayName: 'Bedroom'),
  den(displayName: 'Den'),
  bathroom(displayName: 'Bathroom'),
  laundry(displayName: 'Laundry & HVAC'),
  parkingSpace(displayName: 'Parking & transportation'),
  outdoorAmenities(displayName: 'Outdoor Amenities'),
  recreationalAmenities(displayName: 'Recreational Amenities');

  final String displayName;
  const DetailedInfoStep({required this.displayName});
}
