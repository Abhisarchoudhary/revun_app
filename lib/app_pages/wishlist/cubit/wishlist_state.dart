import 'package:rypm_app/models/all_wishlist_model.dart';
import 'package:rypm_app/models/properties_list_model.dart';
import 'package:rypm_app/models/wishlist_details_model.dart';

class WishListState {
  final bool isLoading;
  final bool showBottomButton;
  final bool showWishlistDelete;
  // final List<WishlistModel> wishListItems;
  // final List<PropertiesData> dummyWishlistPropertyList;
  final String? currentMenuOption;
  final String? lastSelectedMenuOption;
  final String? wishlistTitle;
  final List<PropertiesListData> selectedItemsList;
  final List<int> selectedWishlistItemsList;
  final List<PropertiesListData>? likedPropertiesList;
  final GetAllWishlistModel? getAllWishlistModel;
  final WishlistDetailsData? wishlistDetailsModel;

  WishListState({
    this.isLoading = false,
    this.showBottomButton = false,
    this.showWishlistDelete = false,
    // this.wishListItems = const [],
    // this.dummyWishlistPropertyList = const [],
    this.currentMenuOption,
    this.lastSelectedMenuOption,
    this.wishlistTitle,
    this.selectedItemsList = const [],
    this.selectedWishlistItemsList = const [],
    this.likedPropertiesList = const [],
    this.getAllWishlistModel,
    this.wishlistDetailsModel,
  });

  static const _unset = Object();

  factory WishListState.initial() {
    return WishListState(
      isLoading: false,
      showBottomButton: false,
      showWishlistDelete: false,
      // wishListItems: [
      //   WishlistModel(
      //     name: "Liked",
      //     propertyCount: 129,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Toronto",
      //     propertyCount: 8,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Ontario",
      //     propertyCount: 10,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Mississauga",
      //     propertyCount: 12,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Brampton",
      //     propertyCount: 20,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Hamilton",
      //     propertyCount: 10,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Ottawa",
      //     propertyCount: 5,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Windsor",
      //     propertyCount: 8,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Toronto",
      //     propertyCount: 7,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Ontario",
      //     propertyCount: 9,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Mississauga",
      //     propertyCount: 8,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Brampton",
      //     propertyCount: 9,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Hamilton",
      //     propertyCount: 10,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Ottawa",
      //     propertyCount: 9,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      //   WishlistModel(
      //     name: "Windsor",
      //     propertyCount: 4,
      //     image: tempImage[getRandomBedUpTo3()],
      //   ),
      // ],
      // dummyWishlistPropertyList: const [],
      currentMenuOption: null,
      lastSelectedMenuOption: null,
      wishlistTitle: null,
      selectedItemsList: const [],
      selectedWishlistItemsList: const [],
      likedPropertiesList: const [],
      getAllWishlistModel: null,
      wishlistDetailsModel: null
    );
  }

  WishListState copyWith({
    Object? isLoading = _unset,
    Object? showBottomButton = _unset,
    Object? showWishlistDelete = _unset,
    // Object? wishListItems = _unset,
    Object? dummyWishlistPropertyList = _unset,
    Object? currentMenuOption = _unset,
    Object? lastSelectedMenuOption = _unset,
    Object? wishlistTitle = _unset,
    Object? selectedItemsList = _unset,
    Object? selectedWishlistItemsList = _unset,
    Object? likedPropertiesList = _unset,
    Object? getAllWishlistModel = _unset,
    Object? wishlistDetailsModel = _unset,
  }) {
    return WishListState(
      isLoading: identical(isLoading, _unset)
          ? this.isLoading
          : isLoading as bool,
      showBottomButton:
          identical(showBottomButton, _unset)
              ? this.showBottomButton
              : showBottomButton as bool,
      showWishlistDelete:
          identical(showWishlistDelete, _unset)
              ? this.showWishlistDelete
              : showWishlistDelete as bool,
      // wishListItems:
      //     identical(wishListItems, _unset)
      //         ? this.wishListItems
      //         : wishListItems as List<WishlistModel>,
      // dummyWishlistPropertyList:
      //     identical(dummyWishlistPropertyList, _unset)
      //         ? this.dummyWishlistPropertyList
      //         : dummyWishlistPropertyList as List<PropertiesData>,
      currentMenuOption:
          identical(currentMenuOption, _unset)
              ? this.currentMenuOption
              : currentMenuOption as String?,
      lastSelectedMenuOption:
          identical(lastSelectedMenuOption, _unset)
              ? this.lastSelectedMenuOption
              : lastSelectedMenuOption as String?,
      wishlistTitle:
          identical(wishlistTitle, _unset)
              ? this.wishlistTitle
              : wishlistTitle as String?,
      selectedItemsList:
          identical(selectedItemsList, _unset)
              ? this.selectedItemsList
              : selectedItemsList as List<PropertiesListData>,
      selectedWishlistItemsList:
          identical(selectedWishlistItemsList, _unset)
              ? this.selectedWishlistItemsList
              : selectedWishlistItemsList as List<int>,
      likedPropertiesList:
          identical(likedPropertiesList, _unset)
              ? this.likedPropertiesList
              : likedPropertiesList as List<PropertiesListData>,
      getAllWishlistModel: identical(getAllWishlistModel, _unset)
          ? this.getAllWishlistModel
          : getAllWishlistModel as GetAllWishlistModel,
      wishlistDetailsModel: identical(wishlistDetailsModel, _unset)
          ? this.wishlistDetailsModel
          : wishlistDetailsModel as WishlistDetailsData,
    );
  }
}

// class WishlistModel {
//   // final String id;
//   final String name;
//   final double propertyCount;
//   final String image;
//
//   const WishlistModel({
//     // required this.id,
//     required this.name,
//     required this.propertyCount,
//     required this.image,
//   });
// }
