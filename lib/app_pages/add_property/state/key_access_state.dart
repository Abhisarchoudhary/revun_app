part of '../add_property_state.dart';

class KeyAccessState {
  final OwnerAvailableOrNot? ownerAvailableOrNot;
  final List<KeyProvided?>? keysProvided;
  final String? lockboxPhotoURL;
  final String? lockboxZoomedPhotoURL;
  final String? keyLocation;
  final String? keyLocationCode;

  int get totalKeysProvided =>
      keysProvided?.fold<int>(
        0,
        (sum, key) => sum + (key?.locations?.length ?? 0),
      ) ??
      0;

  KeyAccessState({
    this.ownerAvailableOrNot,
    this.keysProvided,
    this.lockboxPhotoURL,
    this.lockboxZoomedPhotoURL,
    this.keyLocation,
    this.keyLocationCode,
  });

  factory KeyAccessState.initial() {
    return KeyAccessState(
      keysProvided: [
        KeyProvided(title: "Front Door", image: ImagePath.frontDoor),
        KeyProvided(title: "Back Door", image: ImagePath.bedroomDoor),
        KeyProvided(title: "Side Door", image: ImagePath.sideDoor),
        KeyProvided(title: "Bedroom Door", image: ImagePath.bedroomDoor),
        KeyProvided(title: "Mailbox", image: ImagePath.mailBox),
        KeyProvided(title: "Security gate", image: ImagePath.securityGate),
        KeyProvided(title: "Garage", image: ImagePath.garage),
        KeyProvided(title: "Basement", image: ImagePath.basementIcon),
        KeyProvided(title: "Storage unit", image: ImagePath.storageUnit),
        KeyProvided(title: "Balcony/ Patio door", image: ImagePath.patioIcon),
        KeyProvided(title: "Utility room", image: ImagePath.kitchenAppliances),
        KeyProvided(title: "Common Area", image: ImagePath.nightstand),
        KeyProvided(
          title: "Laundry room",
          image: ImagePath.laundryFacilitiesIcon,
        ),
        KeyProvided(title: "Pool", image: ImagePath.pool),
        KeyProvided(title: "Elevator", image: ImagePath.elevator),
        KeyProvided(title: "Fob/ Access card", image: ImagePath.accessCard),
        KeyProvided(
          title: "Electrical panel",
          image: ImagePath.electricityIcon,
        ),
        KeyProvided(title: "Water Shutoff", image: ImagePath.unitWaterIcon),
        KeyProvided(title: "Intercom system", image: ImagePath.intercomSystem),
        KeyProvided(title: "Garbage Room", image: ImagePath.garbageRoom),
      ],
    );
  }

  KeyAccessState copyWith({
    NullableValue<OwnerAvailableOrNot>? ownerAvailableOrNot,
    List<KeyProvided?>? keysProvided,
    NullableValue<String>? lockboxPhotoURL,
    NullableValue<String>? lockboxZoomedPhotoURL,
    NullableValue<String>? keyLocation,
    NullableValue<String>? keyLocationCode,
  }) {
    return KeyAccessState(
      ownerAvailableOrNot:
          ownerAvailableOrNot?.value ?? this.ownerAvailableOrNot,
      keysProvided: keysProvided ?? this.keysProvided,
      lockboxPhotoURL:
          lockboxPhotoURL != null
              ? lockboxPhotoURL.value
              : this.lockboxPhotoURL,
      lockboxZoomedPhotoURL:
          lockboxZoomedPhotoURL != null
              ? lockboxZoomedPhotoURL.value
              : this.lockboxZoomedPhotoURL,
      keyLocation: keyLocation != null ? keyLocation.value : this.keyLocation,
      keyLocationCode:
          keyLocationCode != null
              ? keyLocationCode.value
              : this.keyLocationCode,
    );
  }
}

class KeyProvided {
  final String title;
  final String image;
  List<String>? locations;
  String? photoURL;
  final List<String> availableLocations = ["Front desk", "Lockbox"];

  KeyProvided({
    required this.title,
    required this.image,
    this.locations,
    this.photoURL,
  });
}
