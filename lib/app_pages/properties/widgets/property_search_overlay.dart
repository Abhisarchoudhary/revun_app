import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:revun/app_pages/properties/cubit/map_cubit.dart';
import 'package:revun/app_pages/properties/cubit/map_state.dart';
import 'package:revun/app_pages/properties/widgets/destination_tile.dart';
import 'package:revun/common_widget/voice_search_button.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/debouncer.dart';
import 'package:revun/utils/image_path.dart';

/// Shared search overlay used by [PropertiesView] and [GoogleMapWidget].
///
/// UI is identical across both surfaces. Parents wire screen-specific
/// behavior through callbacks (move map camera vs. reload property list).
class PropertySearchOverlay extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onClose;
  final VoidCallback onNearbyTap;
  final VoidCallback onLocalInfoTap;
  final void Function(String label, LatLng coords) onCityTap;
  final Future<void> Function(Map<String, dynamic> city) onSuggestionTap;
  final Future<void> Function(String city, String placeId) onRecentTap;

  const PropertySearchOverlay({
    super.key,
    required this.controller,
    required this.onClose,
    required this.onNearbyTap,
    required this.onLocalInfoTap,
    required this.onCityTap,
    required this.onSuggestionTap,
    required this.onRecentTap,
  });

  @override
  State<PropertySearchOverlay> createState() => _PropertySearchOverlayState();
}

class _PropertySearchOverlayState extends State<PropertySearchOverlay> {
  final Debouncer _debouncer = Debouncer(milliseconds: 500);
  late List<String> recentSearches;
  late List<String> recentSearchPlaceIdList;

  @override
  void initState() {
    super.initState();
    recentSearches = PreferencesManager.getStringList(
      PreferencesKeys.recentSearch,
    );
    recentSearchPlaceIdList = PreferencesManager.getStringList(
      PreferencesKeys.recentSearchPlaceId,
    );
  }

  void _saveRecentSearch({required String city, required String placeId}) {
    if (recentSearches.contains(city)) return;
    final list = List<String>.from(recentSearches)..add(city);
    final idList = List<String>.from(recentSearchPlaceIdList)..add(placeId);
    PreferencesManager.setStringList(PreferencesKeys.recentSearch, list);
    PreferencesManager.setStringList(PreferencesKeys.recentSearchPlaceId, idList);
    setState(() {
      recentSearches = list;
      recentSearchPlaceIdList = idList;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MapCubit, MapState>(
      builder: (context, state) {
        final cubit = context.read<MapCubit>();
        return ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              constraints: BoxConstraints(
                maxHeight:
                    MediaQuery.of(context).size.height /
                    (recentSearches.isNotEmpty ? 1.25 : 1.45),
              ),
              decoration: BoxDecoration(
                color: Color(0xFF3D6195).withValues(alpha: 0.5),
                borderRadius: BorderRadiusDirectional.vertical(
                  bottom: Radius.circular(16),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      12.verticalSpace,
                      Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () {
                                widget.controller.clear();
                                context.read<VoiceSearchCubit>().reset();
                                widget.onClose();
                              },
                              child: SizedBox(
                                height: 20,
                                width: 36,
                                child: Transform.scale(
                                  scaleX: 1.1,
                                  child: Icon(
                                    Icons.arrow_back_ios_new,
                                    size: 17,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: BlocConsumer<
                                VoiceSearchCubit,
                                VoiceSearchState
                              >(
                                listener: (context, voiceState) {
                                  if (voiceState.recognizedText !=
                                      widget.controller.text) {
                                    widget.controller.text =
                                        voiceState.recognizedText;
                                    _debouncer.run(() {
                                      cubit.fetchCitySuggestions(
                                        voiceState.recognizedText,
                                      );
                                    });
                                  }
                                },
                                builder: (context, voiceState) {
                                  return TextField(
                                    controller: widget.controller,
                                    style: AppTextStyleSU.regular14(
                                      AppColors.primaryText,
                                    ),
                                    autofocus: true,
                                    decoration: InputDecoration(
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                      hintText:
                                          AppLocalizations.of(
                                            context,
                                          ).searchHere,
                                      hintStyle: AppTextStyleSU.regular14(
                                        AppColors.lightText,
                                      ),
                                      border: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                    ),
                                    onChanged: (value) {
                                      context
                                          .read<VoiceSearchCubit>()
                                          .setRecognizedText(value);
                                      _debouncer.run(() {
                                        cubit.fetchCitySuggestions(value);
                                      });
                                    },
                                  );
                                },
                              ),
                            ),
                            Icon(
                              Icons.search,
                              color: AppColors.lightText,
                              size: 22,
                            ),
                            16.horizontalSpace,
                          ],
                        ),
                      ),
                      20.verticalSpace,
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (recentSearches.isNotEmpty)
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  ).propertySearchRecentSearches,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.textWhiteColor,
                                  ),
                                ),
                              if (recentSearches.isNotEmpty) 8.verticalSpace,
                              if (recentSearches.isNotEmpty)
                                ListView.builder(
                                  keyboardDismissBehavior:
                                      ScrollViewKeyboardDismissBehavior.onDrag,
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount: recentSearches.length,
                                  itemBuilder: (context, index) {
                                    return DestinationTile(
                                      onTap: () async {
                                        await widget.onRecentTap(
                                          recentSearches[index],
                                          recentSearchPlaceIdList.length >
                                                  index
                                              ? recentSearchPlaceIdList[index]
                                              : '',
                                        );
                                      },
                                      iconPath: ImagePath.whiteMapPinIcon,
                                      title: recentSearches[index],
                                      subtitle:
                                          AppLocalizations.of(
                                            context,
                                          ).propertySearchCity,
                                    );
                                  },
                                ),
                              if (recentSearches.isNotEmpty) 8.verticalSpace,
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).propertySearchSuggestedDestinations,
                                style: AppTextStyleSU.regular14(
                                  AppColors.textWhiteColor,
                                ),
                              ),
                              8.verticalSpace,
                              state.citySuggestions.isEmpty
                                  ? ListView(
                                    keyboardDismissBehavior:
                                        ScrollViewKeyboardDismissBehavior
                                            .onDrag,
                                    padding: EdgeInsets.only(bottom: 8),
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    children: [
                                      DestinationTile(
                                        onTap: widget.onNearbyTap,
                                        iconPath:
                                            ImagePath.nearbySuggestionIcon,
                                        title:
                                            AppLocalizations.of(
                                              context,
                                            ).propertySearchNearby,
                                        subtitle:
                                            AppLocalizations.of(
                                              context,
                                            ).propertySearchNearbySubtitle,
                                      ),
                                      DestinationTile(
                                        onTap: widget.onLocalInfoTap,
                                        iconPath:
                                            ImagePath.localInfoSuggestionIcon,
                                        title:
                                            AppLocalizations.of(
                                              context,
                                            ).propertySearchLocalInformation,
                                        subtitle:
                                            AppLocalizations.of(
                                              context,
                                            ).propertySearchLocalInformationSubtitle,
                                      ),
                                      DestinationTile(
                                        onTap:
                                            () => widget.onCityTap(
                                              'New York, USA',
                                              const LatLng(40.712776, -74.005974),
                                            ),
                                        iconPath: ImagePath.newYorkLogo,
                                        title: 'New York, USA',
                                        subtitle:
                                            AppLocalizations.of(
                                              context,
                                            ).propertySearchNewYorkSubtitle,
                                      ),
                                      DestinationTile(
                                        onTap:
                                            () => widget.onCityTap(
                                              'Tokyo, Japan',
                                              const LatLng(35.689487, 139.691711),
                                            ),
                                        iconPath: ImagePath.tokyoLogo,
                                        title: 'Tokyo, Japan',
                                        subtitle:
                                            AppLocalizations.of(
                                              context,
                                            ).propertySearchTokyoSubtitle,
                                      ),
                                      DestinationTile(
                                        onTap:
                                            () => widget.onCityTap(
                                              'Paris, France',
                                              const LatLng(48.856613, 2.352222),
                                            ),
                                        iconPath: ImagePath.parisLogo,
                                        title: 'Paris, France',
                                        subtitle:
                                            AppLocalizations.of(
                                              context,
                                            ).propertySearchParisSubtitle,
                                      ),
                                      DestinationTile(
                                        onTap:
                                            () => widget.onCityTap(
                                              'Toronto, Canada',
                                              const LatLng(43.65107, -79.347015),
                                            ),
                                        iconPath: ImagePath.torontoLogo,
                                        title: 'Toronto, Canada',
                                        subtitle:
                                            AppLocalizations.of(
                                              context,
                                            ).propertySearchTorontoSubtitle,
                                      ),
                                    ],
                                  )
                                  : ListView.builder(
                                    keyboardDismissBehavior:
                                        ScrollViewKeyboardDismissBehavior
                                            .onDrag,
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemCount: state.citySuggestions.length,
                                    itemBuilder: (context, index) {
                                      final city =
                                          state.citySuggestions[index];
                                      return DestinationTile(
                                        onTap: () async {
                                          _saveRecentSearch(
                                            city: city['description'],
                                            placeId: city['place_id'],
                                          );
                                          await widget.onSuggestionTap(city);
                                        },
                                        iconPath: ImagePath.whiteMapPinIcon,
                                        title: city['description'],
                                        subtitle:
                                          AppLocalizations.of(
                                            context,
                                          ).propertySearchCity,
                                        highlightText: widget.controller.text,
                                      );
                                    },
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
        );
      },
    );
  }
}
