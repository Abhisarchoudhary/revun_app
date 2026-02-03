part of '../add_property_state.dart';

class FurnitureState {
  final List<ItemWithOption>? furnitureWithOptions;
  final List<Item>? furnitureItems;

  int get totalSelectedItems {
    int total = 0;

    // Count selected furniture items
    if (furnitureItems != null) {
      total += furnitureItems!.where((item) => item.isSelected).length;
    }

    // Count selected options from furniture items with options
    if (furnitureWithOptions != null) {
      for (final item in furnitureWithOptions!) {
        total += item.selectedOptions.length;
      }
    }

    return total;
  }

  FurnitureState({this.furnitureWithOptions, this.furnitureItems});

  FurnitureState.initial()
    : furnitureWithOptions = [
        ItemWithOption(
          name: 'Seating',
          iconPath: ImagePath.seating,
          options: [
            'Sofa bed',
            'Sofa',
            'Floor Mattress',
            'Toddler bed',
            'Hammock',
            'Cot',
          ],
        ),
        ItemWithOption(
          name: 'Table',
          iconPath: ImagePath.table,
          options: [
            'End Table',
            'Console Table',
            'Coffee Table',
            'Side Table',
            'Nest Tables',
            'Accent Table',
          ],
        ),
        ItemWithOption(
          name: 'Lighting',
          iconPath: ImagePath.lighting,
          options: [
            'Wall Sconces',
            'Floor Lamps',
            'Table Lamps',
            'Recessed Lighting',
            'Chandeliers',
            'Pendant Lights',
          ],
        ),
      ],
      furnitureItems = [
        Item(name: 'TV', iconPath: ImagePath.tv),
        Item(name: 'Sound\nSystem', iconPath: ImagePath.soundSystem),
        Item(name: 'Air\nConditioning', iconPath: ImagePath.airConditioning),
        Item(name: 'Heating', iconPath: ImagePath.heatingIcon),
        Item(name: 'Dining\nTable', iconPath: ImagePath.diningTable),
        Item(name: 'Fire\nExtinguisher', iconPath: ImagePath.fireExtinguisher),
        Item(name: 'Mini\nFridge', iconPath: ImagePath.miniFridge),
        Item(name: 'Wall\nHangings', iconPath: ImagePath.wallHangings),
        Item(name: 'Indoor\nPlants', iconPath: ImagePath.indoorPlants),
        Item(name: 'Game\nHub', iconPath: ImagePath.gameHub),
      ];

  FurnitureState copyWith({
    List<ItemWithOption>? furnitureWithOptions,
    List<Item>? furnitureItems,
  }) {
    return FurnitureState(
      furnitureWithOptions: furnitureWithOptions ?? this.furnitureWithOptions,
      furnitureItems: furnitureItems ?? this.furnitureItems,
    );
  }
}

class ItemWithOption {
  final String name;
  final String iconPath;
  bool isSelected;
  List<String> options;
  List<String> selectedOptions;

  ItemWithOption({
    required this.name,
    required this.iconPath,
    this.isSelected = false,
    this.options = const [],
    this.selectedOptions = const [],
  });
}

class Item {
  final String name;
  final String iconPath;
  bool isSelected;

  Item({required this.name, required this.iconPath, this.isSelected = false});
}
