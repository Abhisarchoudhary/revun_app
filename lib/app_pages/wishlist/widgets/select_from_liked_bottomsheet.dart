import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_state.dart';
import 'package:revun/common_widget/property_list_widget.dart';
import 'package:revun/models/properties_list_model.dart';
import 'package:revun/models/wishlist_details_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class SelectFromLikedBottomSheet extends StatefulWidget {
  final void Function(List<PropertiesListData> selectedIds) onDoneTap;
  const SelectFromLikedBottomSheet({super.key, required this.onDoneTap});

  @override
  _SelectFromLikedBottomSheetState createState() =>
      _SelectFromLikedBottomSheetState();
}

class _SelectFromLikedBottomSheetState
    extends State<SelectFromLikedBottomSheet> {
  // List<PropertiesData> dummyPropertyList = [];
  // List<PropertiesData> selectedPropertyList = [];
  List<PropertiesListData> selectedIds = [];
  @override
  void initState() {
    final wishListCubit = context.read<WishListCubit>();
    wishListCubit.getAllLikedApiCall();
    // wishListCubit.generateDummyPropertyList(15);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // dummyPropertyList = List.generate(
    //   15,
    //       (index) => PropertiesData(
    //     price: getRandomPrice1000And2000(),
    //     bed: getRandomBedUpTo10(),
    //     bath: getRandomBedUpTo10(),
    //     address: "Portland St. Mississauga, ON",
    //     image: tempImage[getRandomBedUpTo3()],
    //   ),
    // );
    return BlocBuilder<WishListCubit, WishListState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            // title: Text('Add from - Liked'),
            centerTitle: true,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                height: 40.h,
                width: 40.w,
                margin:  EdgeInsets.fromLTRB(12.w, 8, 8, 8),
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: AppColors.backButtonBGColor,
                  borderRadius: BorderRadius.circular(60.r),
                  border: Border.all(
                    color: AppColors.backButtonBorderColor,
                    width: 1.5,
                  ),
                ),
                child: SvgPicture.asset(ImagePath.closeIcon,
                    color: Colors.black),
              ),
            ),
            leadingWidth: 60.w,
            actions: [
                Text("${selectedIds.length} Selected",style: AppTextStyleSU.semiBold16(AppColors.primaryColor),),
                16.horizontalSpace,
              // InkWell(
              //   onTap:
              //       selectedIds.isNotEmpty
              //           ? () => widget.onDoneTap(selectedIds)
              //           : null,
              //   child: Container(
              //     margin: EdgeInsets.all(8),
              //     padding: EdgeInsets.all(4),
              //     decoration: BoxDecoration(
              //       color:
              //       selectedIds.isNotEmpty
              //               ? AppColors.primaryColor
              //               : AppColors.backButtonBGColor,
              //       borderRadius: BorderRadius.circular(60),
              //       border: Border.all(
              //         color:
              //         selectedIds.isNotEmpty
              //                 ? AppColors.primaryColor
              //                 : AppColors.backButtonBorderColor,
              //         width: 1.5,
              //       ),
              //     ),
              //     child: Icon(
              //       Icons.check,
              //       color: AppColors.textWhiteColor,
              //     ),
              //   ),
              // ),
            ],
          ),
          body: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Column(
                children: [
                  24.verticalSpace,
                  Expanded(
                    child: ListView.separated(
                      itemCount: (state.likedPropertiesList?.where((element) => !(state.wishlistDetailsModel?.properties?.any((subElement) => subElement.id == element.id) ?? false)).toList() ?? []).length,
                      // itemCount: state.likedPropertiesList?.length ?? 0,
                      separatorBuilder: (context, index) => 16.verticalSpace,
                      itemBuilder: (context, index) {
                        final property = (state.likedPropertiesList?.where((element) => !(state.wishlistDetailsModel?.properties?.any((subElement) => subElement.id == element.id) ?? false)).toList() ?? [])[index];
                        // final property = state.likedPropertiesList?[index];
                        return PropertyListWidget(
                          propertyId: property.id,
                          price: (property.price ?? 0).toDouble(),
                          onTap: () {},
                          image: property.thumbnailUrl ?? '',
                          address: property.address ?? '',
                          bed: property.bedrooms ?? '',
                          bath: property.bathrooms?.toString() ?? '',
                          isFavourite: true,
                          showCheckBox: true,
                          selectedCheckBox: selectedIds.contains(property),
                          onChangeCheckbox: (value) {
                            if (value!) {
                              selectedIds.add(property);
                            } else {
                              selectedIds.remove(property);
                            }
                            setState(() {});
                            // context
                            //     .read<WishListCubit>()
                            //     .updateSelectedWishListItems(index, value!);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
              Visibility(
                visible: selectedIds.isNotEmpty,
                child: Positioned(
                  bottom: 40.h,
                  child: GestureDetector(
                    onTap: () {
                      widget.onDoneTap(selectedIds);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 15,
                          sigmaY: 15,
                        ),
                        child: Container(
                          // height: 50.h,
                          // width: 147.w,
                          padding: EdgeInsets.symmetric(vertical: 16,horizontal: 24),
                          decoration: BoxDecoration(
                            color: const Color(0x80001D3D),
                            borderRadius: BorderRadius.circular(
                              16.r,
                            ),
                            border: Border.all(
                              color: const Color(0xFFD1D5DC),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SvgPicture.asset(
                                height: 16.h,
                                width: 16.w,
                                ImagePath.addCircleIcon,
                                colorFilter: const ColorFilter.mode(
                                  Color(0xFFD1D5DC),
                                  BlendMode.srcIn,
                                ),
                              ),
                              10.horizontalSpace,
                              Text(
                                "Add to ${state.wishlistTitle}",
                                style: AppTextStyleSU.semiBold17(
                                    AppColors.textWhiteColor,
                                    textHeight: 1.3
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
