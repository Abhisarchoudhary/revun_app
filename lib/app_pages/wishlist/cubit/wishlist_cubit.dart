import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/wishlist_services.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_state.dart';
import 'package:revun/app_pages/wishlist/widgets/delete_from_wishlist_dialog.dart';
import 'package:revun/app_pages/wishlist/widgets/move_wishlist_dialog.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/models/all_wishlist_model.dart';
import 'package:revun/models/properties_list_model.dart';
import 'package:revun/models/reels/reel.dart';
import 'package:revun/models/remove_wishlist_model.dart';
import 'package:revun/models/wishlist_details_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/app_enums.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/stack_dialog_loader.dart';

import '../../../models/all_likes_model.dart';
import '../../../models/liked_model.dart';

class WishListCubit extends Cubit<WishListState> {
  WishListCubit() : super(WishListState.initial());

  addToWishListApiCall(
    List<String> ids,
    String wishlistId, {
    WishlistType? type,
  }) async {
    final Map<String, dynamic> postData = {};
    if (type != null) postData['type'] = type.name;
    postData[type == WishlistType.REEL ? 'reel_ids' : 'property_ids'] = ids;
    LikedModel? property = await WishlistServices.addToWishlist(
      postData,
      wishlistId,
    );
    if (property != null) {
      // emit(state.copyWith(propertyDetailsModel: property));
    }
  }

  Future<AllWishlistData?> createWishlistApiCall(
    String wishlistName, {
    bool isNavigateToNext = false,
    WishlistType? type,
  }) async {
    try {
      StackDialogLoader.show();
      Map<String, dynamic> postData = <String, dynamic>{};
      postData['name'] = wishlistName;
      if (type != null) postData['type'] = type.name;
      var wishlistData = await WishlistServices.createWishlist(postData);

      if (wishlistData != null) {
        List<AllWishlistData> st = [];
        st.addAll(state.getAllWishlistModel?.data ?? []);
        st.add(
          // 1,
          AllWishlistData(
            count: 0,
            id: wishlistData.id,
            name: wishlistData.name,
            properties: [],
          ),
        );

        GetAllWishlistModel updatedData = GetAllWishlistModel(
          statusCode: state.getAllWishlistModel?.statusCode,
          success: state.getAllWishlistModel?.success,
          message: state.getAllWishlistModel?.message,
          data: st,
        );

        emit(state.copyWith(getAllWishlistModel: updatedData));
        // if(isNavigateToNext) {
        //   NavigationService.goBack;
        // await Future.delayed(Durations.extralong4);
        // print("Navigation done form here");
        // NavigationService.navigateTo(AppRoutes.wishlistListView,arguments: {
        //   "title": wishlistName,
        //   "id": wishlistData.id,
        //   "wishListIndex": st.indexOf(st.last),
        // });
        // }
        return wishlistData;
      }
    } finally {
      StackDialogLoader.hide();
    }
    return null;
  }

  Future<void> addToLikedApiCall(
    String propertyId, {
    WishlistType? type,
  }) async {
    try {
      StackDialogLoader.show();
      final Map<String, dynamic> postData = {};
      if (type != null) postData['type'] = type.name;
      postData[type == WishlistType.REEL ? 'reel_id' : 'property_id'] =
          propertyId;
      LikedModel? property = await WishlistServices.addToLiked(postData);
      if (property != null) {
        // emit(state.copyWith(propertyDetailsModel: property));
      }
    } finally {
      StackDialogLoader.hide();
    }
  }

  Future<void> removeLikedApiCall(
    List<String> propertyId, {
    WishlistType? type,
  }) async {
    final Map<String, dynamic> postData = {};
    if (type != null) postData['type'] = type.name;
    postData[type == WishlistType.REEL ? 'reel_ids' : 'property_ids'] =
        propertyId;
    await WishlistServices.removeFromLiked(postData);
    getAllLikedApiCall(type: type);
  }

  Future<void> deleteWishlistApiCall() async {
    final fullWishList = List<AllWishlistData>.from(
      state.getAllWishlistModel?.data ?? [],
    );
    final selectedIndexes = List<int>.from(state.selectedWishlistItemsList);

    // Get wishlist IDs to delete
    final List<String> ids =
        selectedIndexes
            .map((index) => fullWishList[index].id)
            .whereType<String>() // filter out nulls if any
            .toList();

    // Prepare payload
    Map<String, dynamic> postData = {'wishlist_ids': ids};

    // Call API
    RemoveWishlistModel? wishlistData = await WishlistServices.deleteWishlist(
      postData,
    );

    // If API successful, update local state
    if (wishlistData != null) {
      // Sort indexes in reverse to avoid shift
      final sortedIndexes = List<int>.from(selectedIndexes)
        ..sort((a, b) => b.compareTo(a));

      for (int index in sortedIndexes) {
        if (index >= 0 && index < fullWishList.length) {
          fullWishList.removeAt(index);
        }
      }

      GetAllWishlistModel updatedData = GetAllWishlistModel(
        statusCode: state.getAllWishlistModel?.statusCode,
        success: state.getAllWishlistModel?.success,
        message: state.getAllWishlistModel?.message,
        data: fullWishList,
      );

      emit(
        state.copyWith(
          getAllWishlistModel: updatedData,
          selectedWishlistItemsList: const <int>[],
          showWishlistDelete: false,
        ),
      );
    }
  }

  Future<void> getAllLikedApiCall({WishlistType? type}) async {
    emit(state.copyWith(isLoading: true));
    GetAllLikedModel? likedProperties = await WishlistServices.getAllLiked(
      type: type,
    );
    if (likedProperties != null) {
      if (type == WishlistType.REEL) {
        emit(
          state.copyWith(
            likedReelsList: likedProperties.data?.reels,
            isLoading: false,
          ),
        );
      } else {
        emit(
          state.copyWith(
            likedPropertiesList: likedProperties.data?.properties,
            isLoading: false,
          ),
        );
      }
    } else {
      emit(state.copyWith(isLoading: false));
    }
  }

  /// Loads the library list for the active tab. Pass `type: 'REEL'` for the
  /// Tours tab; omit (default) for properties. Same model holds either set.
  Future<void> getAllWishlistApiCall({WishlistType? type}) async {
    GetAllWishlistModel? wishlist = await WishlistServices.getAllWishlist(
      type: type,
    );
    if (wishlist != null) {
      emit(state.copyWith(getAllWishlistModel: wishlist));
    }
  }

  Future<void> getWishlistDetailsApiCall(String wishlistId, {WishlistType? type}) async {
    emit(state.copyWith(isLoading: true));

    WishlistDetailsModel? detailsModel =
        await WishlistServices.getWishlistDetails(
          pageNumber: 1,
          pageSize: 50,
          wishlistId: wishlistId,
          type: type,
        );
    if (detailsModel != null) {
      emit(
        state.copyWith(
          wishlistDetailsModel: detailsModel.data,
          isLoading: false,
        ),
      );
    } else {
      emit(state.copyWith(isLoading: false)); // Also stop loading on failure
    }
  }

  updateShowWishlistDelete(bool isDelete) {
    if (isDelete) {
      emit(state.copyWith(showWishlistDelete: isDelete));
    } else {
      emit(
        state.copyWith(
          showWishlistDelete: isDelete,
          selectedWishlistItemsList: <int>[],
        ),
      );
    }
  }

  updateSelectedWishList(int itemIndex, bool isSelected) {
    List<int> selectedItems = List<int>.from(state.selectedWishlistItemsList);

    if (isSelected) {
      // Add item if not already selected
      if (!selectedItems.contains(itemIndex)) {
        selectedItems.add(itemIndex);
      }
    } else {
      // Remove item if it exists
      selectedItems.remove(itemIndex);
    }

    emit(state.copyWith(selectedWishlistItemsList: selectedItems));
  }

  void deleteWishlist() {
    WishlistDetailsData? currentWishlistData = state.wishlistDetailsModel;

    if (currentWishlistData == null) {
      emit(
        state.copyWith(
          selectedWishlistItemsList: <int>[],
          showWishlistDelete: false,
        ),
      );
      return;
    }

    List<PropertiesListData> finalWishList = List.from(
      currentWishlistData.properties ?? [],
    );

    List<int> sortedIndices = List.from(state.selectedWishlistItemsList)
      ..sort((a, b) => b.compareTo(a));

    for (var index in sortedIndices) {
      if (index >= 0 && index < finalWishList.length) {
        finalWishList.removeAt(index);
      }
    }

    // Use copyWith if available on WishlistDetailsData
    WishlistDetailsData updatedWishlistData = currentWishlistData.copyWith(
      properties: finalWishList,
      totalCount: finalWishList.length,
    );

    emit(
      state.copyWith(
        wishlistDetailsModel: updatedWishlistData,
        selectedWishlistItemsList: <int>[],
        showWishlistDelete: false,
      ),
    );
  }

  void hideSelectCheckFromMain() {
    emit(
      state.copyWith(
        showWishlistDelete: false,
        selectedWishlistItemsList: <int>[],
      ),
    );
  }

  updateCurrentMenuOption(String? option) {
    bool isMenuOptionSelected = false;
    isMenuOptionSelected =
        option == 'move' ||
        option == 'delete' ||
        option == 'delete liked' ||
        option == 'compare' ||
        option == "add to wishlist"; // ? true : false
    // if (state.currentMenuOption == option) {
    //   isMenuOptionSelected = false;
    // option = null;
    // }
    emit(
      state.copyWith(
        currentMenuOption: option,
        showBottomButton: isMenuOptionSelected,
        selectedItemsList: <PropertiesListData>[],
        selectedReelItemsList: <Reel>[],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Reels grid multi-select (mirrors the property flows, reel_ids based).
  // ---------------------------------------------------------------------------

  void updateSelectedReelItems(Reel reel) {
    final selected = List<Reel>.from(state.selectedReelItemsList);
    if (selected.contains(reel)) {
      selected.remove(reel);
    } else {
      selected.add(reel);
    }
    emit(state.copyWith(selectedReelItemsList: selected));
  }

  void _removeReelLocal(Reel reel, {required bool fromLiked}) {
    if (fromLiked) {
      final list = List<Reel>.from(state.likedReelsList ?? [])..remove(reel);
      emit(state.copyWith(likedReelsList: list));
    } else {
      final d = state.wishlistDetailsModel;
      if (d == null) return;
      final list = List<Reel>.from(d.reels ?? [])..remove(reel);
      emit(state.copyWith(wishlistDetailsModel: d.copyWith(reels: list)));
    }
  }

  /// Compare / delete / move / add-to-wishlist for the reels grid. `wishlistIndex
  /// == 0` is the "All Saved" liked feed. Compare reuses the property comparison
  /// using each reel's linked property id.
  onTapReelBottomButton(int wishlistIndex, String wishlistId) {
    if (state.selectedReelItemsList.isEmpty) {
      ShowAppMessage.showToast(
        "Please select items to do this action",
        type: ToastType.error,
      );
      return;
    }
    final bool fromLiked = wishlistIndex == 0;
    final reelIds =
        state.selectedReelItemsList.map((e) => e.id).whereType<String>().toList();

    if (state.currentMenuOption == 'compare') {
      if (state.selectedReelItemsList.length < 2) {
        ShowAppMessage.showToast(
          "Please select at least 2 items to do this action",
          type: ToastType.error,
        );
        return;
      }
      final propertyIds = state.selectedReelItemsList
          .map((e) => e.property?.id)
          .whereType<String>()
          .toList();
      NavigationService.navigateTo(
        AppRoutes.propertyComparisonPage,
        arguments: propertyIds,
      );
      return;
    }

    if (state.currentMenuOption == 'delete' ||
        state.currentMenuOption == 'delete liked') {
      showDialog(
        context: NavigationService.context,
        builder: (context) => DeleteFromWishlistDialog(
          confirmSubText:
              "Are you sure you want to remove the selected item from your wishlist?",
          titleText: "Delete From Wishlist",
          onCancelPressed: () {
            emit(
              state.copyWith(
                showBottomButton: false,
                selectedReelItemsList: <Reel>[],
                currentMenuOption: '',
              ),
            );
            NavigationService.goBack;
          },
          onDeletePressed: () async {
            if (fromLiked) {
              await removeLikedApiCall(reelIds, type: WishlistType.REEL);
            } else {
              await deleteWishlistProperties(
                propertyIds: reelIds,
                wishlistId: wishlistId,
                type: WishlistType.REEL,
              );
            }
            for (final reel in List<Reel>.from(state.selectedReelItemsList)) {
              _removeReelLocal(reel, fromLiked: fromLiked);
            }
            emit(
              state.copyWith(
                selectedReelItemsList: <Reel>[],
                currentMenuOption: null,
                showBottomButton: false,
              ),
            );
            getAllWishlistApiCall(type: WishlistType.REEL);
            NavigationService.goBack;
          },
        ),
      );
    }

    if (state.currentMenuOption == 'move' ||
        state.currentMenuOption == 'add to wishlist') {
      showModalBottomSheet(
        context: NavigationService.context,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (context) => MoveWishlistDialog(
          isFromAdd: state.currentMenuOption == 'add to wishlist',
          isReel: true,
          currentWishlistId: wishlistId,
          onMovePressed: (moveIndex) async {
            final bool isSuccess = await moveWishlist(
              fromWishlistId: wishlistId,
              toWishlistId: state.getAllWishlistModel?.data?[moveIndex].id ?? '',
              propertyIds: reelIds,
              type: WishlistType.REEL,
            );
            if (isSuccess) {
              for (final reel in List<Reel>.from(state.selectedReelItemsList)) {
                _removeReelLocal(reel, fromLiked: fromLiked);
              }
              updateCurrentMenuOption("");
              NavigationService.navigateTo(
                AppRoutes.wishlistListView,
                arguments: {
                  "title": state.getAllWishlistModel?.data?[moveIndex].name,
                  "id": state.getAllWishlistModel?.data?[moveIndex].id,
                  "wishListIndex": moveIndex,
                  "type": WishlistType.REEL,
                },
              );
            }
            getAllWishlistApiCall(type: WishlistType.REEL);
          },
        ),
      );
    }
  }

  updateLastSelectedMenuOption(String? option) {
    if (state.lastSelectedMenuOption == option) {
      option = null;
    }
    emit(state.copyWith(lastSelectedMenuOption: option));
  }

  void updateSelectedWishListItems(
    PropertiesListData property,
    bool isSelected,
  ) {
    final selectedItems = List<PropertiesListData>.from(
      state.selectedItemsList,
    );

    if (selectedItems.contains(property)) {
      selectedItems.remove(property);
    } else {
      selectedItems.add(property);
    }

    emit(state.copyWith(selectedItemsList: selectedItems));
  }

  // updateSelectedWishListItems(int itemIndex, bool isSelected) {
  //   List<int> selectedItems = [];
  //   selectedItems.addAll(state.selectedItemsList);
  //   isSelected
  //       ? selectedItems.add(itemIndex)
  //       : selectedItems.removeAt(itemIndex);
  //   emit(state.copyWith(selectedItemsList: selectedItems));
  // }

  onTapBottomButton(String title, int wishlistIndex, String wishlistId) {
    // emit(state.copyWith(currentMenuOption: null,selectedItemsList: [],showBottomButton: false));
    if (state.selectedItemsList.isEmpty) {
      ShowAppMessage.showToast(
        "Please select items to do this action",
        type: ToastType.error,
      );
      return;
    }
    if (state.currentMenuOption == 'compare') {
      if (state.selectedItemsList.length < 2) {
        ShowAppMessage.showToast(
          "Please select at least 2 items to do this action",
          type: ToastType.error,
        );
        return;
      } else {
        print("Helloooo => ${state.selectedItemsList.map((e) => e.id!)}");
        NavigationService.navigateTo(
          AppRoutes.propertyComparisonPage,
          arguments: state.selectedItemsList.map((e) => e.id!).toList(),
        );
      }
    }
    if (state.currentMenuOption == 'delete' ||
        state.currentMenuOption == "delete liked") {
      print("state.currentMenuOption ==> ${state.currentMenuOption}");
      showDialog(
        context: NavigationService.context,
        builder:
            (context) => DeleteFromWishlistDialog(
              confirmSubText:
                  "Are you sure you want to remove the selected item from your wishlist?",
              onCancelPressed: () {
                emit(
                  state.copyWith(
                    showBottomButton: false,
                    selectedItemsList: <PropertiesListData>[],
                    currentMenuOption: '',
                  ),
                );
                NavigationService.goBack;
              },
              titleText: "Delete From Wishlist",
              onDeletePressed: () async {
                if (state.currentMenuOption == "delete liked") {
                  // for(int i = 0; i < state.selectedItemsList.length; i++) {
                  await removeLikedApiCall(
                    state.selectedItemsList.map((item) => item.id!).toList(),
                  );
                  // }
                } else {
                  await deleteWishlistProperties(
                    propertyIds:
                        state.selectedItemsList
                            .map((item) => item.id!)
                            .toList(),
                    wishlistId: wishlistId,
                  );
                }
                for (var element in state.selectedItemsList) {
                  deleteWishlistItem(element);
                }
                getAllWishlistApiCall();
                // getWishlistDetailsApiCall(wishlistId);
                // context.read<WishListCubit>().deleteWishlistItem(wishlistIndex);
                NavigationService.goBack;
              },
            ),
      );
    }

    if (state.currentMenuOption == 'move' ||
        state.currentMenuOption == "add to wishlist") {
      showModalBottomSheet(
        context: NavigationService.context,
        useSafeArea: true,
        isScrollControlled: true,
        builder:
            (context) => MoveWishlistDialog(
              isFromAdd: state.currentMenuOption == "add to wishlist",
              currentWishlistId: wishlistId,
              onMovePressed: (moveIndex) async {
                bool isSuccess = await moveWishlist(
                  fromWishlistId: wishlistId,
                  toWishlistId:
                      state.getAllWishlistModel?.data?[moveIndex].id ?? '',
                  propertyIds:
                      state.selectedItemsList.map((e) => e.id!).toList(),
                );
                if (isSuccess) {
                  for (var element in state.selectedItemsList) {
                    deleteWishlistItem(element);
                  }
                  updateCurrentMenuOption("");
                  NavigationService.navigateTo(
                    AppRoutes.wishlistListView,
                    arguments: {
                      "title": state.getAllWishlistModel?.data?[moveIndex].name,
                      "id": state.getAllWishlistModel?.data?[moveIndex].id,
                      "wishListIndex": moveIndex,
                    },
                  );
                }
                getAllWishlistApiCall();
              },
            ),
      );
    }
  }

  void onMoveProperty(int propertyIndex, String targetWishlistName) {
    final currentWishlist = state.wishlistDetailsModel;

    if (currentWishlist == null) return;

    final properties = currentWishlist.properties ?? [];
    if (propertyIndex < 0 || propertyIndex >= properties.length) return;

    // Remove property from current wishlist
    final updatedProperties = List<PropertiesListData>.from(properties);
    final movedProperty = updatedProperties.removeAt(propertyIndex);

    final updatedWishlist = WishlistDetailsData(
      id: currentWishlist.id,
      name: currentWishlist.name,
      tenantId: currentWishlist.tenantId,
      createdAt: currentWishlist.createdAt,
      updatedAt: currentWishlist.updatedAt,
      properties: updatedProperties,
      totalCount: updatedProperties.length,
      pageNumber: currentWishlist.pageNumber,
      pageSize: currentWishlist.pageSize,
    );

    emit(
      state.copyWith(
        wishlistDetailsModel: updatedWishlist,
        selectedItemsList: <PropertiesListData>[],
        showBottomButton: false,
      ),
    );

    // Show success message or other UI feedback
    // _showMoveSuccessMessage(movedProperty, targetWishlistName);
  }

  void updateWishlistTitle(String title, {int? index}) {
    if (index != null) {
      // Update a specific wishlist in getAllWishlistModel
      final currentWishlists = state.getAllWishlistModel;

      if (currentWishlists != null && currentWishlists.data != null) {
        // Create a copy of the current wishlists
        final updatedWishlists = GetAllWishlistModel(
          statusCode: currentWishlists.statusCode,
          success: currentWishlists.success,
          message: currentWishlists.message,
          data: List.from(currentWishlists.data ?? []),
        );

        // Update the specific wishlist at the given index
        if (index >= 0 && index < (updatedWishlists.data?.length ?? 0)) {
          // Assuming data is a list of wishlist items with a 'name' field
          // You'll need to create a new item with updated title
          final updatedItem = updatedWishlists.data![index].copyWith(
            name: title,
            // Preserve other properties
          );
          updatedWishlists.data![index] = updatedItem;
        }

        emit(
          state.copyWith(
            getAllWishlistModel: updatedWishlists,
            wishlistTitle: title,
            currentMenuOption: null,
            showBottomButton: false,
          ),
        );
        return;
      }
    }

    // If no index provided or wishlists are null, just update the title
    emit(
      state.copyWith(
        wishlistTitle: title,
        currentMenuOption: null,
        showBottomButton: false,
      ),
    );
    updateCurrentMenuOption(null);
  }

  renameWishlist({required String wishlistId, required String name}) async {
    try {
      StackDialogLoader.show();
      await WishlistServices.renameWishList(wishlistId: wishlistId, name: name);
    } finally {
      StackDialogLoader.hide();
    }
  }

  moveWishlist({
    required String fromWishlistId,
    required String toWishlistId,
    required List<String> propertyIds,
    WishlistType? type,
  }) async {
    try {
      StackDialogLoader.show();
      return await WishlistServices.moveWishList(
        fromWishlistId: fromWishlistId,
        toWishlistId: toWishlistId,
        propertyIds: propertyIds,
        type: type,
      );
    } finally {
      StackDialogLoader.hide();
    }
  }

  deleteWishlistProperties({
    required List<String> propertyIds,
    required String wishlistId,
    WishlistType? type,
  }) async {
    try {
      StackDialogLoader.show();
      await WishlistServices.deleteWishList(
        propertyIds: propertyIds,
        wishlistId: wishlistId,
        type: type,
      );
    } finally {
      StackDialogLoader.hide();
    }
  }

  void addMoreToWishList(String wishlistId) {
    emit(state.copyWith(isLoading: true));
    getWishlistDetailsApiCall(wishlistId).then((value) {
      emit(state.copyWith(isLoading: false));
    });
  }

  void addToWishlist(
    String targetWishlistId,
    List<PropertiesListData> property,
  ) {
    final allWishlists = state.getAllWishlistModel?.data;
    final currentWishlistDetails = state.wishlistDetailsModel;
    if (allWishlists == null) return;

    // Update the main wishlists list (increment property count for target wishlist)
    final updatedAllWishlists = List<AllWishlistData>.from(allWishlists);

    for (int i = 0; i < updatedAllWishlists.length; i++) {
      final wishlist = updatedAllWishlists[i];
      if (wishlist.id == targetWishlistId) {
        // Increment property count for target wishlist
        updatedAllWishlists[i] = _updateWishlistPropertyCount(wishlist, 1);
        break;
      }
    }

    // If the current view is the target wishlist, update its details too
    WishlistDetailsData? updatedCurrentWishlist;
    if (currentWishlistDetails?.id == targetWishlistId) {
      final currentProperties = currentWishlistDetails?.properties ?? [];
      final updatedProperties = List<PropertiesListData>.from(currentProperties)
        ..addAll(property);

      updatedCurrentWishlist = WishlistDetailsData(
        id: currentWishlistDetails!.id,
        name: currentWishlistDetails.name,
        tenantId: currentWishlistDetails.tenantId,
        createdAt: currentWishlistDetails.createdAt,
        updatedAt: currentWishlistDetails.updatedAt,
        properties: updatedProperties,
        totalCount: updatedProperties.length,
        pageNumber: currentWishlistDetails.pageNumber,
        pageSize: currentWishlistDetails.pageSize,
      );
    }

    final updatedGetAllWishlistModel = state.getAllWishlistModel?.copyWith(
      data: updatedAllWishlists,
    );

    emit(
      state.copyWith(
        getAllWishlistModel: updatedGetAllWishlistModel,
        wishlistDetailsModel: updatedCurrentWishlist ?? currentWishlistDetails,
      ),
    );

    // TODO: Make API call to add property to wishlist
  }

  dynamic _updateWishlistPropertyCount(dynamic wishlist, int change) {
    // Adjust this based on your actual wishlist item structure
    // if (wishlist is Map) {
    //   return {
    //     ...wishlist,
    //     'propertyCount': (wishlist['propertyCount'] ?? 0) + change,
    //   };
    // } else if (wishlist.hasPropertyCount) {
    return wishlist.copyWith(count: (wishlist.count ?? 0) + change);
    // }
    return wishlist;
  }

  void deleteWishlistItem(PropertiesListData property) {
    WishlistDetailsData? currentWishlistData = state.wishlistDetailsModel;

    if (currentWishlistData == null) {
      emit(
        state.copyWith(
          selectedItemsList: <PropertiesListData>[],
          currentMenuOption: null,
          showBottomButton: false,
        ),
      );
      return;
    }

    // Copy current properties
    List<PropertiesListData> finalWishList = List.from(
      currentWishlistData.properties ?? [],
    );

    // Remove the given property
    finalWishList.remove(property);

    // Create updated wishlist data
    WishlistDetailsData updatedWishlistData = WishlistDetailsData(
      id: currentWishlistData.id,
      name: currentWishlistData.name,
      tenantId: currentWishlistData.tenantId,
      createdAt: currentWishlistData.createdAt,
      updatedAt: currentWishlistData.updatedAt,
      properties: finalWishList,
      totalCount: finalWishList.length,
      pageNumber: currentWishlistData.pageNumber,
      pageSize: currentWishlistData.pageSize,
    );

    // Emit updated state
    emit(
      state.copyWith(
        wishlistDetailsModel: updatedWishlistData,
        selectedItemsList: <PropertiesListData>[],
        currentMenuOption: null,
        showBottomButton: false,
      ),
    );
  }
}
