import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' as screen;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/properties/cubit/map_cubit.dart';
import 'package:revun/common_widget/voice_search_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class SearchWithActions extends StatelessWidget {
  final GestureTapCallback onTapToggle;
  final bool isShowList;
  final GestureTapCallback? onTextFieldTap;
  final ValueChanged<String>? onChanged;
  final TextEditingController searchController;
  final GlobalKey? mapButtonKey;
  final GlobalKey? filterButtonKey;
  final GlobalKey? wishlistButtonKey;
  final GlobalKey? calendarButtonKey;
  final bool showBackButton;

  const SearchWithActions({
    super.key,
    required this.onTapToggle,
    required this.isShowList,
    required this.searchController,
    this.onTextFieldTap,
    this.onChanged,
    this.mapButtonKey,
    this.filterButtonKey,
    this.wishlistButtonKey,
    this.calendarButtonKey,
    this.showBackButton = false,
  });

  // final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          showBackButton
              ? const EdgeInsets.fromLTRB(0, 16, 16, 16)
              : const EdgeInsets.all(16),
      child: Row(
        children: [
          if (showBackButton)
            IconButton(
              icon: Icon(Icons.keyboard_arrow_left),
              onPressed: () {
                NavigationService.goBack();
              },
            ),
          // Search Field
          Expanded(
            child: BlocListener<VoiceSearchCubit, VoiceSearchState>(
              listenWhen:
                  (prev, curr) => prev.recognizedText != curr.recognizedText,
              listener: (context, state) {
                searchController.text = state.recognizedText;
                // Optional: trigger search
                if (onChanged != null) {
                  onChanged!(state.recognizedText);
                }
              },
              child: Container(
                height: 48.h,
                padding: EdgeInsets.only(left: 4.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: AppColors.fieldBorderColor,
                    width: 1.5,
                  ),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onTap: onTextFieldTap,
                          readOnly: onTextFieldTap != null,
                          controller: searchController,
                          textInputAction: TextInputAction.search,
                          style: AppTextStyleSU.semiBold12(
                            AppColors.textBlackColor,
                          ),
                          decoration: InputDecoration(
                            hintText: AppLocalizations.of(context).commonSearch,
                            // contentPadding: EdgeInsets.zero,
                            contentPadding: EdgeInsets.only(top: 1.5.h),
                            hintStyle: AppTextStyleSU.regular16(
                              AppColors.lightText,
                            ),
                            border: InputBorder.none,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(left: 4.w),
                              child: Icon(
                                Icons.search,
                                color: Colors.grey,
                                size: 20,
                              ),
                            ),
                            prefixIconConstraints: BoxConstraints(
                              maxWidth: 24.w,
                            ),
                            focusedBorder: InputBorder.none,
                          ),
                          onChanged: onChanged,
                        ),
                      ),
                      // if (isVoiceSearchEnabled) VoiceSearchButton(),
                      4.horizontalSpace,
                      GestureDetector(
                        key: mapButtonKey,
                        onTap: onTapToggle,
                        child: Container(
                          margin: EdgeInsets.all(3),
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.backButtonBGColor,
                            // color: Color(0xFFEAF7FF),
                            // color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            // border: Border.all(
                            //   color: AppColors.lightGrayBorderColor,
                            //   width: 1.5,
                            // ),
                          ),
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                isShowList
                                    ? ImagePath.listviewIcon
                                    : ImagePath.searchMapIcon,
                                height: 24.h,
                                width: 24.w,
                                // fit: BoxFit.fill,
                              ),
                              4.horizontalSpace,
                              Text(
                                isShowList
                                    ? AppLocalizations.of(context).commonList
                                    : AppLocalizations.of(context).commonMap,
                                style: AppTextStyleSU.regular17(
                                  AppColors.primaryText,
                                  textHeight: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          4.horizontalSpace,
          // Round Icon Buttons
          _iconButton(
            ImagePath.filterIcon,
            () => NavigationService.navigateTo(AppRoutes.rentalPreferencesView),
            key: filterButtonKey,
          ),
          4.horizontalSpace,
          _iconButton(ImagePath.propertyHeartIcon, () async {
            await NavigationService.navigateTo(AppRoutes.wishlistView);
            context.read<MapCubit>().loadPropertiesList();
          }, key: wishlistButtonKey),
          4.horizontalSpace,
          InkWell(
            key: calendarButtonKey,
            onTap: () {
              NavigationService.navigateTo(AppRoutes.yourTourView);
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                _iconButton(ImagePath.calenderOutlineIcon, () {
                  NavigationService.navigateTo(AppRoutes.yourTourView);
                }),
                Padding(
                  padding: EdgeInsets.only(top: 6.h),
                  child: Text(
                    DateTime.now().day.toString(),
                    style: AppTextStyleSU.regular16(AppColors.primaryColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconButton(
    String iconPath,
    final GestureTapCallback? onTap, {
    final GestureLongPressCallback? onLongPress,
    final Key? key,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: 48.h,
        height: 48.w,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(shape: BoxShape.circle),
        child: SvgPicture.asset(
          iconPath,
          height: 24.h,
          width: 24.w,
          colorFilter: const ColorFilter.mode(
            AppColors.primaryColor,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
