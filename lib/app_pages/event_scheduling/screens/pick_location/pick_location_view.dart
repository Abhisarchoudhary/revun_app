import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/gif_loading_dialog_widget.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:speech_to_text/speech_to_text.dart';

class PickLocationView extends StatefulWidget {
  const PickLocationView({super.key});

  @override
  State<PickLocationView> createState() => _State();
}

class _State extends State<PickLocationView> {
  final TextEditingController _searchController = TextEditingController();
  List<RYPMOfficeLocation> _filteredLocations = [];
  SpeechToText speech = SpeechToText();

  @override
  void initState() {
    context.read<EventSchedulingCubit>().initializePickLocation();
    super.initState();

    // Initialize filtered locations with all locations
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _filteredLocations =
          context.read<EventSchedulingCubit>().state.rypmOfficeLocations ?? [];
      setState(() {});
    });
  }

  void _filterLocations(String query) {
    final locations =
        context.read<EventSchedulingCubit>().state.rypmOfficeLocations ?? [];
    if (query.isEmpty) {
      setState(() {
        _filteredLocations = locations;
      });
      return;
    }

    final lowercaseQuery = query.toLowerCase();
    setState(() {
      _filteredLocations =
          locations.where((location) {
            final nameLower = location.name.toLowerCase();
            final addressLower = location.address.toLowerCase();
            return nameLower.contains(lowercaseQuery) ||
                addressLower.contains(lowercaseQuery);
          }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            60.verticalSpace,
            InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              borderRadius: BorderRadius.circular(50),
              child: SizedBox(
                height: 40.h,
                width: 40.w,
                child: Center(
                  child: SvgIcon(
                    assetPath: ImagePath.backThemeIcon,
                    height: 40.h,
                    width: 40.w,
                  ),
                ),
              ),
            ),
            24.verticalSpace,
            // Text(
            //   "Schedule Event",
            //   style: AppTextStyleSU.semiBold16(
            //     AppColors.lightText,
            //     textHeight: 18 / 16,
            //   ),
            // ),
            // 8.verticalSpace,
            RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).eventSchedulingPickA,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).eventSchedulingLocationWord,
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment2),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).eventSchedulingForYourEventExclaim,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            Container(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: AppColors.textClayColor),
              ),
              child: Row(
                children: [
                  SvgIcon(assetPath: ImagePath.newSearchIcon, height: 15.h),
                  4.horizontalSpace,
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: _filterLocations,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: AppLocalizations.of(context).eventSchedulingSearchCity,
                        hintStyle: AppTextStyleSU.regular14(
                          AppColors.lightText,
                        ),
                      ),
                      style: AppTextStyleSU.regular14(AppColors.primaryText),
                    ),
                  ),
                  4.horizontalSpace,
                  _searchController.text.isNotEmpty
                      ? GestureDetector(
                        onTap: () {
                          speech.stop();
                          _searchController.clear();
                          _filterLocations('');
                        },
                        child: Icon(
                          Icons.close,
                          size: 18,
                          color: AppColors.lightText,
                        ),
                      )
                      : GestureDetector(
                        onTap: () {
                          // Implement voice search functionality here using speech_to_text package
                          speech.initialize().then((value) {
                            if (value) {
                              speech.listen(
                                onResult: (result) {
                                  _searchController.text =
                                      result.recognizedWords;
                                  _filterLocations(result.recognizedWords);
                                },
                              );
                            }
                          });
                        },
                        child: SvgIcon(
                          assetPath: ImagePath.speakIcon,
                          height: 15.h,
                        ),
                      ),
                ],
              ),
            ),
            24.verticalSpace,
            Expanded(
              child:
                  _filteredLocations.isEmpty
                      ? Center(
                        child: Text(
                          AppLocalizations.of(context).eventSchedulingNoLocationsFound,
                          style: AppTextStyleSU.regular14(
                            AppColors.lightText,
                            textHeight: 18 / 14,
                          ),
                        ),
                      )
                      : GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.7,
                          crossAxisSpacing: 16.w,
                          mainAxisSpacing: 16.h,
                        ),
                        padding: EdgeInsets.zero,
                        itemBuilder: (context, index) {
                          return _LocationWidget(
                            location: _filteredLocations[index],
                          );
                        },
                        itemCount: _filteredLocations.length,
                      ),
            ),
            16.verticalSpace,
            BlocBuilder<EventSchedulingCubit, EventSchedulingState>(
              builder: (context, state) {
                return AppCommonButtonContainer(
                  text: AppLocalizations.of(context).eventSchedulingContinue,
                  onPressed: () async {
                    Future.delayed(Duration(seconds: 3),() => NavigationService.goBack,);
                    await showDialog(context: context, builder: (context) => GifLoadingDialogWidget(),);
                    context
                        .read<EventSchedulingCubit>()
                        .pickLocationContinueButtonPressed();
                  },
                  borderRadius: BorderRadius.circular(16.r),
                  isDisabled: state.selectedRYPMOfficeLocation == null,
                );
              },
            ),
            10.verticalSpace,
            StepIndicator(index: 4, totalSteps: 6),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class _LocationWidget extends StatelessWidget {
  final RYPMOfficeLocation location;

  const _LocationWidget({required this.location});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventSchedulingCubit, EventSchedulingState>(
      builder: (context, state) {
        return GestureDetector(
          onTap: () {
            context.read<EventSchedulingCubit>().selectRYPMOfficeLocation(
              location,
            );
          },
          child: Container(
            padding: EdgeInsets.fromLTRB(10.w, 10.h, 10.w, 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(
                width: state.selectedRYPMOfficeLocation == location ? 3.w : 1.5.w,
                color:
                    state.selectedRYPMOfficeLocation == location
                        ? AppColors.primaryColor
                        : AppColors.disableButtonColor,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: Image.asset(
                    location.imagePath,
                    height: 140.h,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                10.verticalSpace,
                Text(
                  location.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
                8.verticalSpace,
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 3.h),
                      child: SvgIcon(
                        assetPath: ImagePath.mapPinIcon,
                        height: 12.h,
                        width: 10.w,
                      ),
                    ),
                    4.horizontalSpace,
                    Expanded(
                      child: Text(
                        location.address,
                        style: AppTextStyleSU.regular14(
                          AppColors.primaryText,
                          textHeight: 16 / 14,
                        ),
                        maxLines: 3,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
