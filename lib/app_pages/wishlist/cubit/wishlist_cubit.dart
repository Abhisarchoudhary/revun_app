import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/wishlist_services.dart';
import 'package:rypm_app/app_pages/wishlist/cubit/wishlist_state.dart';
import 'package:rypm_app/app_pages/wishlist/widgets/delete_from_wishlist_dialog.dart';
import 'package:rypm_app/app_pages/wishlist/widgets/move_wishlist_dialog.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/models/all_wishlist_model.dart';
import 'package:rypm_app/models/properties_list_model.dart';
import 'package:rypm_app/models/remove_wishlist_model.dart';
import 'package:rypm_app/models/wishlist_details_model.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/stack_dialog_loader.dart';

import '../../../models/all_likes_model.dart';
import '../../../models/liked_model.dart';

class WishListCubit extends Cubit<WishListState> {
  WishListCubit() : super(WishListState.initial());


  addToWishListApiCall(List<String> propertyIds, String wishlistId) async {
    Map<String, dynamic> postData = {
      'property_ids': propertyIds,
    };
    LikedModel? property = await WishlistServices.addToWishlist(
      postData,
      wishlistId,
    );
    if (property != null) {
      // emit(state.copyWith(propertyDetailsModel: property));
    }
  }

  Future<AllWishlistData?> createWishlistApiCall(String wishlistName,{bool isNavigateToNext = false}) async {
    try {
      StackDialogLoader.show();
      Map<String, dynamic> postData = <String, dynamic>{};
      postData['name'] = wishlistName;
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

  Future<void> addToLikedApiCall(String propertyId) async {
    try {
      StackDialogLoader.show();
      Map<String, dynamic> postData = {'property_id': propertyId};
      LikedModel? property = await WishlistServices.addToLiked(postData);
      if (property != null) {
        // emit(state.copyWith(propertyDetailsModel: property));
      }
    } finally {
      StackDialogLoader.hide();
    }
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

  Future<void> removeLikedApiCall(List<String> propertyId) async {
    Map<String, dynamic> postData = {'property_ids': propertyId};
    print("postData--${postData.toString()}");
    await WishlistServices.removeFromLiked(postData);
    getAllLikedApiCall();
  }

  Future<void> getAllLikedApiCall() async {
    emit(state.copyWith(isLoading: true));
    GetAllLikedModel? likedProperties = await WishlistServices.getAllLiked();
    if (likedProperties != null) {
      emit(
        state.copyWith(likedPropertiesList: likedProperties.data?.properties,isLoading: false),
      );
    } else {
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> getAllWishlistApiCall() async {
    GetAllWishlistModel? wishlist = await WishlistServices.getAllWishlist();
    if(wishlist != null) {
      emit(state.copyWith(getAllWishlistModel: wishlist));
    }
  }

  Future<void> getWishlistDetailsApiCall(String wishlistId) async {
    emit(state.copyWith(isLoading: true));

    WishlistDetailsModel? detailsModel = await WishlistServices.getWishlistDetails(pageNumber: 1,pageSize: 50 , wishlistId:wishlistId );
    if (detailsModel != null) {
      emit(state.copyWith(wishlistDetailsModel: detailsModel.data, isLoading: false,));
    }else{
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

    List<PropertiesListData> finalWishList = List.from(currentWishlistData.properties ?? []);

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
        option == 'compare' || option == "add to wishlist"; // ? true : false
    // if (state.currentMenuOption == option) {
    //   isMenuOptionSelected = false;
      // option = null;
    // }
    emit(
      state.copyWith(
        currentMenuOption: option,
        showBottomButton: isMenuOptionSelected,
        selectedItemsList: <PropertiesListData>[],
      ),
    );
  }

  updateLastSelectedMenuOption(String? option) {
    if(state.lastSelectedMenuOption == option) {
      option = null;
    }
    emit(state.copyWith(lastSelectedMenuOption: option));
  }

  void updateSelectedWishListItems(PropertiesListData property, bool isSelected) {
    final selectedItems = List<PropertiesListData>.from(state.selectedItemsList);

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

  onTapBottomButton(String title, int wishlistIndex,String wishlistId) {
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
        print("Helloooo => ${state.selectedItemsList.map((e) => e.id!,)}");
        NavigationService.navigateTo(
          AppRoutes.propertyComparisonPage,
          arguments: state.selectedItemsList.map((e) => e.id!).toList(),
        );
      }
    }
    if (state.currentMenuOption == 'delete' || state.currentMenuOption == "delete liked") {
      print("state.currentMenuOption ==> ${state.currentMenuOption}");
      showDialog(
        context: NavigationService.context,
        builder:
            (context) => DeleteFromWishlistDialog(
              confirmSubText: "Are you sure you want to remove the selected item from your wishlist?",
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
                if(state.currentMenuOption == "delete liked") {
                  // for(int i = 0; i < state.selectedItemsList.length; i++) {
                    await removeLikedApiCall(state.selectedItemsList.map((item) => item.id!).toList());
                  // }
                } else {
                  await deleteWishlistProperties(propertyIds: state.selectedItemsList.map((item) => item.id!).toList(),wishlistId: wishlistId);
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

    if (state.currentMenuOption == 'move' || state.currentMenuOption == "add to wishlist") {
      showModalBottomSheet(
        context: NavigationService.context,
        useSafeArea: true,
        isScrollControlled: true,
        builder:
            (context) => MoveWishlistDialog(
              isFromAdd: state.currentMenuOption == "add to wishlist",
              currentWishlistId: wishlistId,
              onMovePressed:
                  (moveIndex) async {
                    bool isSuccess = await moveWishlist(fromWishlistId: wishlistId,
                        toWishlistId: state.getAllWishlistModel?.data?[moveIndex].id ?? '',
                        propertyIds: state.selectedItemsList.map((e) => e.id!,).toList());
                    if(isSuccess) {
                      for (var element in state.selectedItemsList) {
                        deleteWishlistItem(element);
                      }
                      updateCurrentMenuOption("");
                      NavigationService.navigateTo(AppRoutes.wishlistListView,arguments: {
                        "title": state.getAllWishlistModel?.data?[moveIndex].name,
                        "id": state.getAllWishlistModel?.data?[moveIndex].id,
                        "wishListIndex": moveIndex,
                      });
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

  renameWishlist({required String wishlistId,required String name}) async {
    try {
      StackDialogLoader.show();
      await WishlistServices.renameWishList(wishlistId: wishlistId, name: name);
    } finally {
      StackDialogLoader.hide();
    }
  }

  moveWishlist({required String fromWishlistId,required String toWishlistId,required List<String> propertyIds}) async {
    try {
      StackDialogLoader.show();
      return await WishlistServices.moveWishList(fromWishlistId: fromWishlistId, toWishlistId: toWishlistId, propertyIds: propertyIds);
    } finally {
      StackDialogLoader.hide();
    }
  }

  deleteWishlistProperties({required List<String> propertyIds,required String wishlistId}) async {
    try {
      StackDialogLoader.show();
      await WishlistServices.deleteWishList(propertyIds: propertyIds,wishlistId: wishlistId);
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

  void addToWishlist(String targetWishlistId,List<PropertiesListData> property) {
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
      return wishlist.copyWith(
        count: (wishlist.count ?? 0) + change,
      );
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
    List<PropertiesListData> finalWishList =
    List.from(currentWishlistData.properties ?? []);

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
// class WishListCubit extends Cubit<WishListState> {
//   WishListCubit() : super(WishListState.initial());
//
//
//   // addToWishList(WishlistModel wishlistData) {
//   //   List<WishlistModel> finalWishList = [];
//   //   finalWishList.addAll(state.wishListItems);
//   //   finalWishList.insert(1,wishlistData);
//   //   emit(state.copyWith(wishListItems: finalWishList));
//   // }
//
//   addToWishListApiCall(String propertyId, String wishlistId) async {
//     Map<String, dynamic> postData = {
//       'property_ids': [propertyId],
//     };
//     LikedModel?  property = await WishlistServices.addToWishlist(postData, wishlistId);
//     if(property != null) {
//       // emit(state.copyWith(propertyDetailsModel: property));
//     }
//   }
//
//
//
//   Future<void> createWishlistApiCall(String wishlistName) async {
//       Map<String, dynamic> postData = <String, dynamic>{};
//       postData['name'] = wishlistName;
//       var wishlistData = await WishlistServices.createWishlist(postData);
//
//       if(wishlistData != null) {
//         List<AllWishlistData> st = [];
//         st.addAll(state.getAllWishlistModel?.data ?? []);
//         st.insert(1, AllWishlistData(count: 0,id: wishlistData.id,name: wishlistData.name,properties: []));
//
//         GetAllWishlistModel updatedData = GetAllWishlistModel(
//           statusCode: state.getAllWishlistModel?.statusCode,
//           success:  state.getAllWishlistModel?.success,
//           message:  state.getAllWishlistModel?.message,
//           data: st
//         );
//
//         emit(state.copyWith(getAllWishlistModel: updatedData));
//       }
//   }
//
//   Future<void> addToLikedApiCall(String propertyId) async {
//       Map<String, dynamic> postData = {
//         'property_id': propertyId,
//       };
//       LikedModel?  property = await WishlistServices.addToLiked(postData);
//       if(property != null) {
//         // emit(state.copyWith(propertyDetailsModel: property));
//       }
//   }
//   Future<void> removeLikedApiCall(String propertyId, int index) async {
//       Map<String, dynamic> postData = {
//         'property_id': propertyId,
//       };
//       print("postData--${postData.toString()}");
//       await WishlistServices.removeFromLiked(postData);
//   }
//
//   Future<void> getAllLikedApiCall() async {
//       GetAllLikedModel? likedProperties = await WishlistServices.getAllLiked();
//       if(likedProperties != null) {
//         emit(state.copyWith(likedPropertiesList: likedProperties.data?.properties));
//       }
//   }
//
//   Future<void> getAllWishlistApiCall() async {
//
//       GetAllWishlistModel? wishlist = await WishlistServices.getAllWishlist();
//       if(wishlist != null) {
//         emit(state.copyWith(getAllWishlistModel: wishlist));
//       }
//   }
//
//   updateShowWishlistDelete(bool isDelete) {
//     emit(state.copyWith(showWishlistDelete: isDelete));
//   }
//
//   updateSelectedWishList(int itemIndex, bool isSelected) {
//     List<int> selectedItems = [];
//     selectedItems.addAll(state.selectedWishlistItemsList);
//     isSelected ? selectedItems.add(itemIndex) : selectedItems.removeAt(itemIndex);
//     emit(state.copyWith(selectedWishlistItemsList: selectedItems));
//   }
//
//   // void deleteWishlist() {
//   //   List<WishlistModel> finalWishList = List.from(state.wishListItems);
//   //   // Sort selected indices in descending order to safely remove
//   //   List<int> sortedIndices = List.from(state.selectedWishlistItemsList)..sort((a, b) => b.compareTo(a));
//   //
//   //   for (var index in sortedIndices) {
//   //     if (index >= 0 && index < finalWishList.length) {
//   //       finalWishList.removeAt(index);
//   //     }
//   //   }
//   //   emit(state.copyWith(wishListItems: finalWishList,selectedWishlistItemsList: <int>[],showWishlistDelete: false));
//   // }
//
//   updateCurrentMenuOption(String? option) {
//     bool isMenuOptionSelected = false;
//     isMenuOptionSelected = option == 'move' || option == 'delete' || option == 'compare';// ? true : false
//     if(state.currentMenuOption == option) {
//       isMenuOptionSelected = false;
//       // option = null;
//     }
//     emit(state.copyWith(currentMenuOption: option,showBottomButton: isMenuOptionSelected,selectedItemsList: <int>[],));
//   }
//
//   updateSelectedWishListItems(int itemIndex, bool isSelected) {
//     List<int> selectedItems = [];
//     selectedItems.addAll(state.selectedItemsList);
//     isSelected ? selectedItems.add(itemIndex) : selectedItems.removeAt(itemIndex);
//     emit(state.copyWith(selectedItemsList: selectedItems));
//   }
//
//   onTapBottomButton(String title,int wishlistIndex) {
//     // emit(state.copyWith(currentMenuOption: null,selectedItemsList: [],showBottomButton: false));
//     if(state.selectedItemsList.isEmpty) {
//       ShowAppMessage.showToast("Please select items to do this action",type: ToastType.error);
//       return;
//     }
//     if(state.currentMenuOption == 'compare') {
//       if(state.selectedItemsList.length < 2) {
//         ShowAppMessage.showToast("Please select at least 2 items to do this action",type: ToastType.error);
//         return;
//       } else {
//         NavigationService.navigateTo(AppRoutes.propertyComparisonPage,arguments: state.selectedItemsList.length);
//       }
//     }
//     if(state.currentMenuOption == 'delete') {
//       showDialog(context: NavigationService.context, builder: (context) => DeleteFromWishlistDialog(
//         onCancelPressed: () {
//           emit(state.copyWith(showBottomButton: false,selectedItemsList: <int>[],currentMenuOption: ''));
//           NavigationService.goBack;
//         },
//         wishlistName: title,onDeletePressed:  () {
//         // context.read<WishListCubit>().deleteWishlistItem(wishlistIndex);
//         NavigationService.goBack;
//       },),);
//     }
//
//     if(state.currentMenuOption == 'move') {
//       // showDialog(context: NavigationService.context, builder: (context) => MoveWishlistDialog(onMovePressed: (moveIndex) => onMoveProperty(wishlistIndex,moveIndex),),);
//     }
//   }
//
//   // onMoveProperty(int index, int moveIndex) {
//   //   List<WishlistModel> updatedWishList = List.from(state.wishListItems);
//   //
//   //   final currentMoveItem = updatedWishList[moveIndex];
//   //   // Replace with a new updated model (immutability safe)
//   //   updatedWishList[moveIndex] = WishlistModel(
//   //     name: currentMoveItem.name,
//   //     propertyCount: currentMoveItem.propertyCount + state.selectedItemsList.length,
//   //     image: currentMoveItem.image,
//   //   );
//   //
//   //   final currentItem = updatedWishList[index];
//   //
//   //   updatedWishList[index] = WishlistModel(
//   //     name: currentItem.name,
//   //     propertyCount: currentItem.propertyCount - state.selectedItemsList.length,
//   //     image: currentItem.image,
//   //   );
//   //   generateDummyPropertyList(currentItem.propertyCount.toInt() - state.selectedItemsList.length);
//   //   emit(state.copyWith(
//   //     wishListItems: updatedWishList,
//   //     selectedItemsList: <int>[],
//   //     currentMenuOption: null,
//   //     showBottomButton: false,
//   //   ));
//   // }
//
//   generateDummyPropertyList(int listCount) {
//     List<PropertiesData> dummyList = [];
//     dummyList = List.generate(
//       listCount,
//           (index) => PropertiesData(
//         price: getRandomPrice1000And2000(),
//         bed: getRandomBedUpTo10(),
//         bath: getRandomBedUpTo10(),
//         address: "Portland St. Mississauga, ON",
//         image: tempImage[getRandomBedUpTo3()],
//       ),
//     );
//     emit(state.copyWith(dummyWishlistPropertyList: dummyList,selectedItemsList: <int>[]));
//   }
//
//   // updateWishlistTitle(String title,{int? index}) {
//   //   if(index != null) {
//   //     List<WishlistModel> finalWishList = List.from(state.wishListItems);
//   //     finalWishList[index] = WishlistModel(
//   //       name: title,
//   //       propertyCount: finalWishList[index].propertyCount,
//   //       image: finalWishList[index].image,
//   //     );
//   //     emit(state.copyWith(wishListItems: finalWishList,wishlistTitle: title,currentMenuOption: null,showBottomButton: false));
//   //     return;
//   //   }
//   //   emit(state.copyWith(wishlistTitle: title,currentMenuOption: null,showBottomButton: false));
//   //   updateCurrentMenuOption(null);
//   // }
//   //
//   // void addMoreToWishList(int index,{bool addToLike = false}) {
//   //   // Create a new list from existing wishListItems
//   //   List<WishlistModel> updatedWishList = List.from(state.wishListItems);
//   //
//   //   final currentItem = updatedWishList[index];
//   //   // Replace with a new updated model (immutability safe)
//   //   updatedWishList[index] = WishlistModel(
//   //     name: currentItem.name,
//   //     propertyCount: currentItem.propertyCount + state.selectedItemsList.length,
//   //     image: currentItem.image,
//   //   );
//   //   if(addToLike) {
//   //     updatedWishList[0] = WishlistModel(
//   //     name: updatedWishList[0].name,
//   //     propertyCount: updatedWishList[0].propertyCount + state.selectedItemsList.length,
//   //     image: updatedWishList[0].image,
//   //   );
//   //   }
//   //   generateDummyPropertyList(currentItem.propertyCount.toInt() + state.selectedItemsList.length);
//   //   emit(state.copyWith(
//   //     wishListItems: updatedWishList,
//   //     selectedItemsList: <int>[],
//   //     currentMenuOption: null,
//   //     showBottomButton: false,
//   //   ));
//   // }
//   //
//   // void addToLikeCount() {
//   //   // Create a new list from existing wishListItems
//   //   List<WishlistModel> updatedWishList = List.from(state.wishListItems);
//   //
//   //   updatedWishList[0] = WishlistModel(
//   //     name: updatedWishList[0].name,
//   //     propertyCount: updatedWishList[0].propertyCount + 1,
//   //     image: updatedWishList[0].image,
//   //   );
//   //   emit(state.copyWith(
//   //     wishListItems: updatedWishList,
//   //     // selectedItemsList: <int>[],
//   //     // currentMenuOption: null,
//   //     // showBottomButton: false,
//   //   ));
//   // }
//   //
//   // void removeLikedWishlist() {
//   //   // Create a new list from existing wishListItems
//   //   // List<WishlistModel> updatedWishList = List.from(state.wishListItems);
//   //
//   //   // updatedWishList[0] = WishlistModel(
//   //   //   name: updatedWishList[0].name,
//   //   //   propertyCount: updatedWishList[0].propertyCount - 1,
//   //   //   image: updatedWishList[0].image,
//   //   // );
//   //
//   //   emit(state.copyWith(
//   //     wishListItems: updatedWishList,
//   //     // selectedItemsList: <int>[],
//   //     // currentMenuOption: null,
//   //     // showBottomButton: false,
//   //   ));
//   //
//   //
//   //   emit(state.copyWith(
//   //     propertiesModel: state.propertiesModel?.copyWith(data: updatedList),
//   //   ));
//   //
//   // }
//   //
//   // unFavoriteProperty({required int mainWishlistIndex,required int index}) {
//   //   List<WishlistModel> updatedWishList = List.from(state.wishListItems);
//   //   final currentItem = updatedWishList[mainWishlistIndex];
//   //   // Replace with a new updated model (immutability safe)
//   //   updatedWishList[mainWishlistIndex] = WishlistModel(
//   //     name: currentItem.name,
//   //     propertyCount: currentItem.propertyCount - 1,
//   //     image: currentItem.image,
//   //   );
//   //   List<PropertiesData> dummyList = List.from(state.dummyWishlistPropertyList);
//   //   dummyList.removeAt(index);
//   //   emit(state.copyWith(
//   //     wishListItems: updatedWishList,
//   //     dummyWishlistPropertyList: dummyList,
//   //   ));
//   // }
//   //
//   // void deleteWishlistItem(int wishlistIndex) {
//   //   // Create a copy of the original list
//   //   List<PropertiesData> finalWishList = List.from(state.dummyWishlistPropertyList);
//   //   List<WishlistModel> updatedWishList = List.from(state.wishListItems);
//   //   // Sort selected indices in descending order to safely remove
//   //   List<int> sortedIndices = List.from(state.selectedItemsList)..sort((a, b) => b.compareTo(a));
//   //
//   //   for (var index in sortedIndices) {
//   //     if (index >= 0 && index < finalWishList.length) {
//   //       finalWishList.removeAt(index);
//   //     }
//   //   }
//   //   final currentItem = updatedWishList[wishlistIndex];
//   //   // Replace with a new updated model (immutability safe)
//   //   updatedWishList[wishlistIndex] = WishlistModel(
//   //     name: currentItem.name,
//   //     propertyCount: currentItem.propertyCount - state.selectedItemsList.length,
//   //     image: currentItem.image,
//   //   );
//   //   // Emit updated state
//   //   emit(state.copyWith(
//   //     wishListItems: updatedWishList,
//   //     dummyWishlistPropertyList: finalWishList,
//   //     selectedItemsList: <int>[],
//   //     currentMenuOption: null,
//   //     showBottomButton: false,
//   //   ));
//   // }
//
// }