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
  engineeredWood("Engineered Wood"),
  laminate("Laminate"),
  vinylPlank("Vinyl Plank"),
  vinylSheet("Vinyl Sheet"),
  tileCeramic("Tile - Ceramic"),
  tilePorcelain("Tile - Porcelain"),
  naturalStone("Natural Stone (Granite / Marble / Slate)"),
  carpet("Carpet"),
  bamboo("Bamboo"),
  cork("Cork"),
  concrete("Concrete");

  final String displayName;
  const FlooringType(this.displayName);
}

enum FireplaceType {
  woodBurning("Wood-Burning Fireplace"),
  gas("Gas Fireplace"),
  electric("Electric Fireplace"),
  ethanol("Ethanol Fireplace"),
  pelletStove("Pellet Stove Fireplace"),
  decorative("Decorative / Non-Functional Fireplace");

  final String displayName;
  const FireplaceType(this.displayName);
}

enum BalconyType {
  open("Open Balcony"),
  covered("Covered Balcony"),
  juliet("Juliet Balcony"),
  wraparound("Wraparound Balcony"),
  rooftopTerrace("Rooftop Terrace");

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
  curtainsDrapes("Curtains / Drapes"),
  sheerCurtains("Sheer Curtains"),
  rollerBlinds("Roller Blinds"),
  romanBlinds("Roman Blinds"),
  venetianBlinds("Venetian Blinds (Wood / Faux Wood)"),
  verticalBlinds("Vertical Blinds"),
  cellularShades("Cellular / Honeycomb Shades"),
  pleatedShades("Pleated Shades"),
  shutters("Shutters (Plantation / Cafe Style)");

  final String displayName;
  const WindowCovering(this.displayName);
}
