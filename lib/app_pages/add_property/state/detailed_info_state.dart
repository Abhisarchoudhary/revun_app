part of '../add_property_state.dart';

class DetailedInfo {
  final FlooringType? flooringType;
  final FireplaceType? fireplaceType;
  final BalconyType? balconyType;
  final HasWindow? hasWindow;
  final WindowCovering? windowCovering;

  DetailedInfo({
    this.flooringType,
    this.fireplaceType,
    this.balconyType,
    this.hasWindow,
    this.windowCovering,
  });

  DetailedInfo copyWith({
    NullableValue<FlooringType>? flooringType,
    NullableValue<FireplaceType>? fireplaceType,
    NullableValue<BalconyType>? balconyType,
    NullableValue<HasWindow>? hasWindow,
    NullableValue<WindowCovering>? windowCovering,
  }) {
    return DetailedInfo(
      flooringType:
          flooringType != null ? flooringType.value : this.flooringType,
      fireplaceType:
          fireplaceType != null ? fireplaceType.value : this.fireplaceType,
      balconyType: balconyType != null ? balconyType.value : this.balconyType,
      hasWindow: hasWindow != null ? hasWindow.value : this.hasWindow,
      windowCovering:
          windowCovering != null ? windowCovering.value : this.windowCovering,
    );
  }
}

enum FlooringType {
  hardwood("Hardwood"),
  carpet("Carpet"),
  tile("Tile"),
  laminate("Laminate"),
  vinyl("Vinyl"),
  other("Other");

  final String displayName;
  const FlooringType(this.displayName);
}

enum FireplaceType {
  wood("Wood"),
  gas("Gas"),
  electric("Electric"),
  none("None");

  final String displayName;
  const FireplaceType(this.displayName);
}

enum BalconyType {
  covered("Covered"),
  uncovered("Uncovered"),
  none("None");

  final String displayName;
  const BalconyType(this.displayName);
}

enum HasWindow {
  yes("Yes"),
  no("No");

  final String displayName;
  const HasWindow(this.displayName);
}

enum WindowCovering {
  blinds("Blinds"),
  curtains("Curtains/Drapes"),
  shades("Shades"),
  none("None");

  final String displayName;
  const WindowCovering(this.displayName);
}
