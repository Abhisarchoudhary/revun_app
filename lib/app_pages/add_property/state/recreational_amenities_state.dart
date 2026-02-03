part of '../add_property_state.dart';

class RecreationalAmenitiesState {
  final List<Item>? items;

  int get totalSelectedItems {
    int total = 0;
    if (items != null) {
      total += items!.where((item) => item.isSelected).length;
    }
    return total;
  }

  RecreationalAmenitiesState({this.items = const []});

  static RecreationalAmenitiesState initial() {
    return RecreationalAmenitiesState(
      items: [
        Item(name: "Meeting\nRoom", iconPath: ImagePath.meetingRoomIcon),
        Item(name: "Gym", iconPath: ImagePath.gymIcon),
        Item(name: "Games\nRoom", iconPath: ImagePath.gamesRoomIcon),
        Item(name: "Library", iconPath: ImagePath.libraryIcon),
        Item(name: "Billiards\nRoom", iconPath: ImagePath.billiardsRoomIcon),
        Item(name: "Steam\nRoom", iconPath: ImagePath.steamRoomIcon),
        Item(name: "Basketball", iconPath: ImagePath.basketballIcon),
        Item(name: "Indoor\nPool", iconPath: ImagePath.indoorPoolIcon),
        Item(name: "Piano\nLounge", iconPath: ImagePath.pianoLoungeIcon),
        Item(name: "Child Play\nArea", iconPath: ImagePath.childPlayAreaAmenitiesIcon),
        Item(name: "Golf\nRange", iconPath: ImagePath.golfRangeIcon),
        Item(name: "Yoga/Pilates\nRoom", iconPath: ImagePath.yogaRoomIcon),
        Item(name: "Rec\nRoom", iconPath: ImagePath.recRoomIcon),
        Item(name: "Party\nRoom", iconPath: ImagePath.partyRoomIcon),
        Item(name: "Movie\nRoom", iconPath: ImagePath.movieRoomIcon),
        Item(name: "Whirlpool", iconPath: ImagePath.whirlpoolIcon),
        Item(name: "Sauna", iconPath: ImagePath.saunaIcon),
        Item(name: "Outdoor\nPool", iconPath: ImagePath.outdoorPoolAmenitiesIcon),
        Item(name: "Tennis", iconPath: ImagePath.tennisCourtIcon),
        Item(name: "Bowling\nAlley", iconPath: ImagePath.bowlingAlleyIcon),
        Item(name: "Mini\nBar", iconPath: ImagePath.buildingMiniBarIcon),
      ],
    );
  }

  RecreationalAmenitiesState copyWith({List<Item>? items}) {
    return RecreationalAmenitiesState(items: items ?? this.items);
  }
}
