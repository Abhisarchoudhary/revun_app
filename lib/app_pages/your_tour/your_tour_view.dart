import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/my_investments/services/services_view.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/app_pages/schedule_tour/event_pin_view.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_state.dart';
import 'package:revun/app_pages/your_tour/tour_map_view.dart';
import 'package:revun/app_pages/your_tour/widgets/new_tour_list_widget.dart';
import 'package:revun/app_pages/your_tour/widgets/task_list_widget.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/feature_onboarding_overlay.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

part 'widgets/calendar_map_widget.dart';
part 'widgets/empty_tour_list_widget.dart';
part 'widgets/need_to_login_widget.dart';

class YourTourView extends StatefulWidget {
  const YourTourView({super.key});

  @override
  State<YourTourView> createState() => _YourTourViewState();
}

class _YourTourViewState extends State<YourTourView> {
  final ScrollController _sheetScrollController = ScrollController();
  TextEditingController fromDateController = TextEditingController();
  TextEditingController toDateController = TextEditingController();
  bool isShowFilter = false;
  DateTime? _visibleDate;
  List<DateSectionOffset> _dateOffsets = [];

  // 0 = hidden, 1 = loading, 2 = shown
  final ValueNotifier<int> _pastEventsState = ValueNotifier<int>(0);
  bool _hasPastEvents = false;
  bool _needsInitialScroll = true;
  bool _isListReversed = false;

  @override
  void initState() {
    context.read<YourTourCubit>().resetFilterAndDate();
    // Set status bar to light theme
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
    );

    _sheetScrollController.addListener(_onScroll);
    super.initState();
  }

  void _onScroll() {
    final offset = _sheetScrollController.offset;

    for (int i = _dateOffsets.length - 1; i >= 0; i--) {
      if (offset >= _dateOffsets[i].offset - 100) {
        if (_visibleDate != _dateOffsets[i].date) {
          setState(() {
            _visibleDate = _dateOffsets[i].date;
          });
        }
        break;
      }
    }
  }

  void _loadPastEvents() {
    if (_pastEventsState.value != 0 || !_hasPastEvents) return;
    _pastEventsState.value = 1; // loading — banner shows
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      _pastEventsState.value = 2; // shown — items append above, offset stays
    });
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (_pastEventsState.value != 0 || !_hasPastEvents) return false;
    // Pull-down at visual top loads previous events.
    // Reversed list: visual top == maxScrollExtent end. Pull-down → pixels > max + 50, overscroll > 0.
    // Non-reversed list: visual top == 0. Pull-down → pixels < -50, overscroll < 0.
    if (notification is ScrollUpdateNotification) {
      final max = notification.metrics.maxScrollExtent;
      final pixels = notification.metrics.pixels;
      if (_isListReversed ? pixels > max + 50 : pixels < -50) {
        _loadPastEvents();
      }
    }
    if (notification is OverscrollNotification) {
      if (_isListReversed
          ? notification.overscroll > 0
          : notification.overscroll < 0) {
        _loadPastEvents();
      }
    }
    return false;
  }

  @override
  void dispose() {
    _pastEventsState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFilterEnable =
        fromDateController.text.isEmpty || toDateController.text.isEmpty;
    final bool isListEmpty = context.select<YourTourCubit, bool>((c) {
      final tours = c.state.tourAndTaskResponse?.data?.tours ?? [];
      final tasks = c.state.tourAndTaskResponse?.data?.tasks ?? [];
      return tours.isEmpty && tasks.isEmpty;
    });
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
    );

    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.eventsOnboardingScreen,
      pages: _eventsOnboardingPages(),
      child: Scaffold(
        appBar: CommonAppbar(
          title: isShowFilter ? "" : AppLocalizations.of(context).yourTourMyEvents,
          actions:
              isShowFilter
                  ? [
                    InkResponse(
                      onTap: () {
                        setState(() => isShowFilter = false);
                        fromDateController.clear();
                        toDateController.clear();
                        context.read<YourTourCubit>().resetFilterAndDate();
                      },
                      child: Row(
                        children: [
                          Icon(
                            Icons.close,
                            color:
                                isFilterEnable
                                    ? AppColors.activeBorderColor
                                    : AppColors.primaryColor,
                            size: 20,
                          ),
                          8.horizontalSpace,
                          Text(
                            AppLocalizations.of(context).yourTourClear,
                            style: AppTextStyleSU.regular18(
                              isFilterEnable
                                  ? AppColors.activeBorderColor
                                  : AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    16.horizontalSpace,
                    BlocBuilder<YourTourCubit, YourTourState>(
                      builder: (context, state) {
                        // Enable Apply once a date range is chosen or a filter
                        // tab other than the default (All) is selected.
                        final bool canApply =
                            (fromDateController.text.isNotEmpty &&
                                    toDateController.text.isNotEmpty) ||
                                state.selectedFilter != TourAndTaskFilter.all;
                        return InkResponse(
                          onTap: () {
                            if (!canApply) return;
                            context.read<YourTourCubit>().fetchTour(
                              status: state.selectedFilter.displayName,
                              startDate: fromDateController.text,
                              endDate: toDateController.text,
                            );
                            setState(() => isShowFilter = false);
                          },
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check,
                                color:
                                    canApply
                                        ? AppColors.primaryColor
                                        : AppColors.activeBorderColor,
                                size: 20,
                              ),
                              8.horizontalSpace,
                              Text(
                                AppLocalizations.of(context).yourTourApply,
                                style: AppTextStyleSU.semiBold18(
                                  canApply
                                      ? AppColors.newPrimaryColor
                                      : AppColors.activeBorderColor,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    16.horizontalSpace,
                  ]
                  : [
                    BlocBuilder<YourTourCubit, YourTourState>(
                      builder: (context, state) {
                        return ValueListenableBuilder<int>(
                          valueListenable: _pastEventsState,
                          builder: (context, pastState, _) {
                            final showPast = pastState == 2;
                            final List<Map<String, dynamic>> combinedList =
                                _getCombinedTourTaskList(state);
                            final now = DateTime.now();
                            final today = DateTime(
                              now.year,
                              now.month,
                              now.day,
                            );
                            final displayList =
                                combinedList.where((item) {
                                  final date = item['date'] as DateTime;
                                  return showPast ||
                                      !DateTime(
                                        date.year,
                                        date.month,
                                        date.day,
                                      ).isBefore(today);
                                }).toList();
                            final bool isEmpty = displayList.isEmpty;
                            return Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (isEmpty) return;
                                    Navigator.of(
                                      context,
                                    ).push(ServicesView.route());
                                  },
                                  child: SvgIcon(
                                    assetPath: ImagePath.mapAdd,
                                    height: 48.h,
                                    width: 48.w,
                                    color:
                                        isEmpty
                                            ? AppColors.disableButtonTextColor
                                            : null,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    if (isEmpty) return;
                                    setState(() => isShowFilter = true);
                                  },
                                  child: SvgIcon(
                                    assetPath: ImagePath.mapFilter,
                                    height: 48.h,
                                    width: 48.w,
                                    color:
                                        isEmpty
                                            ? AppColors.disableButtonTextColor
                                            : null,
                                  ),
                                ),
                                6.horizontalSpace,
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ],
        ),
        body: BlocBuilder<YourTourCubit, YourTourState>(
          builder: (context, state) {
            List<Map<String, dynamic>> combinedList = _getCombinedTourTaskList(
              state,
            );
            combinedList.sort(
              (a, b) =>
                  (a['date'] as DateTime).compareTo(b['date'] as DateTime),
            );

            // Split into past and today/future
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);
            _hasPastEvents = combinedList.any((item) {
              final date = item['date'] as DateTime;
              return DateTime(date.year, date.month, date.day).isBefore(today);
            });

            // Reversed list: scroll to top (maxScrollExtent) on first data load
            if (_needsInitialScroll &&
                !state.isLoading &&
                combinedList.isNotEmpty) {
              _needsInitialScroll = false;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (_sheetScrollController.hasClients) {
                  _sheetScrollController.jumpTo(
                    _sheetScrollController.position.maxScrollExtent,
                  );
                }
              });
            }

            return Stack(
              alignment: AlignmentGeometry.bottomCenter,
              children: [
                Column(
                  children: [
                    if (isShowFilter)
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: MyAccountTextField(
                                labelTextSize: 16,
                                labelWidget: SizedBox.shrink(),
                                labelSpace: 0.verticalSpace,
                                readOnly: true,
                                hintText: AppLocalizations.of(context).yourTourFrom,
                                suffixIcon: SizedBox(
                                  height: 24.h,
                                  width: 24.w,
                                  child: Center(
                                    child: SvgIcon(
                                      assetPath: ImagePath.calenderIcon,
                                      height: 24.h,
                                      width: 24.w,
                                    ),
                                  ),
                                ),
                                onTap: () async {
                                  final picked = await showCustomDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime.now().subtract(
                                      const Duration(days: 365),
                                    ),
                                    lastDate: DateTime.now().add(
                                      const Duration(days: 365),
                                    ),
                                  );
                                  if (picked != null) {
                                    fromDateController.text = DateFormat(
                                      'yyyy-MM-dd',
                                    ).format(picked);
                                    setState(() {});
                                  }
                                },
                                controller: fromDateController,
                              ),
                            ),
                            15.horizontalSpace,
                            Expanded(
                              child: MyAccountTextField(
                                labelTextSize: 16,
                                labelWidget: SizedBox.shrink(),
                                labelSpace: 0.verticalSpace,
                                readOnly: true,
                                hintText: AppLocalizations.of(context).yourTourTo,
                                suffixIcon: SizedBox(
                                  height: 24.h,
                                  width: 24.w,
                                  child: Center(
                                    child: SvgIcon(
                                      assetPath: ImagePath.calenderIcon,
                                      height: 24.h,
                                      width: 24.w,
                                    ),
                                  ),
                                ),
                                onTap: () async {
                                  final picked = await showCustomDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime.now().subtract(
                                      const Duration(days: 365),
                                    ),
                                    lastDate: DateTime.now().add(
                                      const Duration(days: 365),
                                    ),
                                  );
                                  if (picked != null) {
                                    toDateController.text = DateFormat(
                                      'yyyy-MM-dd',
                                    ).format(picked);
                                    setState(() {});
                                  }
                                },
                                controller: toDateController,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (isShowFilter) 12.verticalSpace,
                    if (isShowFilter)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: List.generate(4, (index) {
                            return GestureDetector(
                              onTap: () {
                                context
                                    .read<YourTourCubit>()
                                    .updateSelectedFilter(
                                      TourAndTaskFilter.values[index],
                                    );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.w),
                                decoration: BoxDecoration(
                                  // borderRadius: BorderRadius.circular(8.r),
                                  border:
                                      state.selectedFilter ==
                                              TourAndTaskFilter.values[index]
                                          ? Border(
                                            bottom: BorderSide(
                                              color: AppColors.primaryText,
                                              width: 2.w,
                                            ),
                                          )
                                          : null,
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      TourAndTaskFilter
                                          .values[index]
                                          .displayName,
                                      style:
                                          state.selectedFilter ==
                                                  TourAndTaskFilter
                                                      .values[index]
                                              ? AppTextStyleSU.semiBold16(
                                                AppColors.primaryColor,
                                                textHeight: 1.5,
                                              )
                                              : AppTextStyleSU.regular16(
                                                AppColors.primaryColor,
                                                textHeight: 1.5,
                                              ),
                                    ),
                                    if (state.selectedFilter ==
                                        TourAndTaskFilter.values[index])
                                      Text(
                                        "  ${combinedList.length}",
                                        style: AppTextStyleSU.regular18(
                                          AppColors.secondaryText,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    if (isShowFilter) 16.verticalSpace,

                    // CalendarMapWidget(),
                    Expanded(
                      child: NotificationListener<ScrollNotification>(
                        onNotification: _handleScrollNotification,
                        child: ValueListenableBuilder<int>(
                          valueListenable: _pastEventsState,
                          builder: (context, pastState, _) {
                            final showPast = pastState == 2;
                            final isLoadingPast = pastState == 1;
                            final displayList =
                                combinedList.where((item) {
                                  final date = item['date'] as DateTime;
                                  return showPast ||
                                      !DateTime(
                                        date.year,
                                        date.month,
                                        date.day,
                                      ).isBefore(today);
                                }).toList();

                            final bool showStatusWidget =
                                state.isLoading ||
                                (token == null || token!.isEmpty) ||
                                displayList.isEmpty;
                            final int tourCount =
                                showStatusWidget ? 0 : displayList.length;
                            final int totalCount =
                                showStatusWidget ? 1 : tourCount;
                            _isListReversed = totalCount > 1;

                            return Column(
                              children: [
                                // Loading Previous Events banner
                                if (isLoadingPast)
                                  Container(
                                    height: 56.h,
                                    width: double.infinity,
                                    color: AppColors.newPrimaryColor.withValues(
                                      alpha: 0.16,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      ).yourTourLoadingPreviousEvents,
                                      style: AppTextStyleSU.regular14(
                                        const Color(0xFF1259BC),
                                      ),
                                    ),
                                  ),
                                Expanded(
                                  child: ListView.builder(
                                    reverse: _isListReversed,
                                    key: const PageStorageKey<String>(
                                      'my_unique_list_id',
                                    ),
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: EdgeInsets.only(
                                      bottom: 90.h,
                                      top: 12,
                                    ),
                                    controller: _sheetScrollController,
                                    itemCount: totalCount,
                                    itemBuilder: (context, index) {
                                      // Status widget (loading / login / empty)
                                      final contentIndex = index;
                                      if (showStatusWidget &&
                                          contentIndex == 0) {
                                        final decoration = BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(16.r),
                                          ),
                                        );
                                        if (state.isLoading) {
                                          return const SizedBox.shrink();
                                        }
                                        if (token == null || token!.isEmpty) {
                                          return Padding(
                                            padding: EdgeInsets.only(
                                              top: 100.r,
                                            ),
                                            child: NeedToLoginWidget(),
                                          );
                                        }
                                        return Container(
                                          height: getScreenHeight() - 145,
                                          decoration: decoration,
                                          child: _EmptyTourListWidget(),
                                        );
                                      }

                                      // Tour / task items (reversed mapping)
                                      final tourIndex =
                                          showStatusWidget
                                              ? contentIndex - 1
                                              : contentIndex;
                                      final dataIndex =
                                          tourCount - 1 - tourIndex;
                                      return _buildTourItem(
                                        displayList,
                                        dataIndex,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                // Hide the Map button when not logged in or the list is empty.
                if (!isListEmpty && token != null && token!.isNotEmpty)
                  Positioned(
                    bottom: 16.h,
                    child: ClipRRect(
                      borderRadius: BorderRadiusGeometry.circular(16.r),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: InkResponse(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TourMapView(),
                              ),
                            );
                          },
                          child: Container(
                            height: 48.h,
                            width: 96.w,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withOpacity(.3),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(16.r),
                                topRight: Radius.circular(16.r),
                              ),
                            ),
                            child: Row(
                              children: [
                                SvgIcon(
                                  assetPath: ImagePath.searchMapIcon,
                                  color: Colors.white,
                                ),
                                8.horizontalSpace,
                                Text(
                                  AppLocalizations.of(context).yourTourMap,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.textWhiteColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (state.isLoading)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: LoadingIndicator(
                          color: AppColors.primaryColor,
                          width: 40,
                          height: 40,
                          radius: 16,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getCombinedTourTaskList(YourTourState state) {
    var tourList = state.tourAndTaskResponse?.data?.tours ?? [];
    var taskList = state.tourAndTaskResponse?.data?.tasks ?? [];
    // 🧮 Apply filter to both lists
    switch (state.selectedFilter) {
      case TourAndTaskFilter.scheduled:
        // Scheduled = everything still active: anything not completed/cancelled.
        tourList =
            tourList
                .where(
                  (t) =>
                      t.propertyScheduleStatus !=
                          PropertyScheduleStatus.completed &&
                      t.propertyScheduleStatus !=
                          PropertyScheduleStatus.cancelled,
                )
                .toList();
        taskList =
            taskList
                .where((t) {
                  final status = t.status?.toLowerCase();
                  return status != PropertyScheduleStatus.completed.name &&
                      status != PropertyScheduleStatus.cancelled.name;
                })
                .toList();
        break;
      case TourAndTaskFilter.canceled:
        tourList =
            tourList
                .where(
                  (t) =>
                      t.propertyScheduleStatus ==
                      PropertyScheduleStatus.cancelled,
                )
                .toList();
        taskList =
            taskList
                .where(
                  (t) =>
                      t.status?.toLowerCase() ==
                      PropertyScheduleStatus.cancelled.name,
                )
                .toList();
        break;
      case TourAndTaskFilter.completed:
        tourList =
            tourList
                .where(
                  (t) =>
                      t.propertyScheduleStatus ==
                      PropertyScheduleStatus.completed,
                )
                .toList();
        taskList =
            taskList
                .where(
                  (t) =>
                      t.status?.toLowerCase() ==
                      PropertyScheduleStatus.completed.name,
                )
                .toList();
        break;
      case TourAndTaskFilter.all:
        break;
    }

    List<Map<String, dynamic>> combinedList = [
      ...tourList.map((t) => {'date': t.date!, 'isTask': false, 'data': t}),
      ...taskList.map((t) => {'date': t.date!, 'isTask': true, 'data': t}),
    ];

    return combinedList;
  }

  Widget _buildTourItem(List<Map<String, dynamic>> displayList, int index) {
    final item = displayList[index];
    final date = item['date'] as DateTime;
    final isTask = item['isTask'] as bool;
    final data = item['data'];
    final formattedDate = DateFormat('EEEE, d MMM').format(date);

    // 📅 Show date header when new day starts
    final showDateHeader =
        index == 0 ||
        DateFormat(
              'EEEE, d MMM',
            ).format(displayList[index - 1]['date'] as DateTime) !=
            formattedDate;

    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showDateHeader) ...[
            LayoutBuilder(
              builder: (context, constraints) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  final box = context.findRenderObject() as RenderBox?;
                  if (box != null) {
                    final position = box.localToGlobal(Offset.zero);
                    final offset = _sheetScrollController.offset + position.dy;

                    if (!_dateOffsets.any((e) => e.date == date)) {
                      _dateOffsets.add(DateSectionOffset(date, offset));
                      _dateOffsets.sort((a, b) => a.offset.compareTo(b.offset));
                    }
                  }
                });
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    formattedDate,
                    style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                  ),
                );
              },
            ),
            16.verticalSpace,
          ],
          GestureDetector(
            onTap: () {
              if (isTask) {
                final taskData = data as TaskData;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TaskDetailsView(taskId: taskData.id!),
                  ),
                );
              } else {
                final tourData = data as Tour;
                print("tour icon ==> ${tourData.id}");
                if (tourData.propertyScheduleStatus ==
                    PropertyScheduleStatus.completed) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => EvenPinView(
                            tourData: tourData,
                            isRatingEnable: true,
                          ),
                    ),
                  );
                } else {
                  print(
                    "tour status ==> ${tourData.propertyScheduleStatus.name}",
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => TourDetailsView(
                            tourId: tourData.id!,
                            tourStatus: tourData.propertyScheduleStatus.name,
                            propertyId: tourData.propertyId,
                            imagePath: tourData.property?.thumbnailImage,
                          ),
                    ),
                  );
                }
              }
            },
            child:
                isTask
                    ? TaskListWidget(tour: data as TaskData)
                    : NewTourListWidget(tour: data as Tour),
          ),
          if (index != displayList.length - 1) 24.verticalSpace,
          if (index == displayList.length - 1) 8.verticalSpace,
        ],
      ),
    );
  }

  List<OnboardingPageData> _eventsOnboardingPages() {
    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Everything, ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Scheduled',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Update the event, reschedule if needed, or use directions and ride options to get there on time.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/events/1.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'See ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Events',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(text: ' on the Map'),
            ],
          ),
        ),
        description:
            "View all your upcoming events by location, so you can plan where you're going next.",
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/events/2.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Navigate',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' the Best Route',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'See the route, share your location, and invite others so everyone arrives on time.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/events/3.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Safety',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(
                text: ' Tools, Built In',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Quick access to help, recordings, and verification, so you feel confident during the tour.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/events/4.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Start Your Tour ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Safely',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Live arrival updates, property details, and a secure PIN to start once your agent arrives.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/events/5.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'How Did This Event Go?',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
          ),
        ),
        description:
            'Your feedback helps keep schedules accurate and events running smoothly.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/events/6.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    ];
  }
}

class DateSectionOffset {
  final DateTime date;
  final double offset;

  DateSectionOffset(this.date, this.offset);
}

class FilterWidget extends StatelessWidget {
  const FilterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<YourTourCubit, YourTourState>(
      builder: (context, state) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                width: 200.w,
                clipBehavior: Clip.hardEdge,
                margin: EdgeInsets.only(top: 116.h, right: 16.w),
                decoration: BoxDecoration(
                  color: AppColors.dividerColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 52.h,
                      decoration: BoxDecoration(
                        color: AppColors.textWhiteColor,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16.r),
                          topRight: Radius.circular(16.r),
                        ),
                      ),
                      child: Row(
                        children: [
                          24.horizontalSpace,
                          Text(
                            AppLocalizations.of(context).yourTourFilters,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryText,
                            ),
                          ),
                          Spacer(),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: SizedBox(
                              height: 40.h,
                              width: 40.w,
                              child: Center(
                                child: SvgIcon(
                                  assetPath: ImagePath.closeIcon,
                                  height: 14.h,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ),
                          ),
                          6.horizontalSpace,
                        ],
                      ),
                    ),
                    4.verticalSpace,
                    ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: TourAndTaskFilter.values.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            context.read<YourTourCubit>().updateSelectedFilter(
                              TourAndTaskFilter.values[index],
                            );
                            Navigator.pop(context);
                          },
                          child: Container(
                            height: 52.h,
                            padding: EdgeInsets.fromLTRB(24.w, 14.h, 0, 14.h),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.r),
                              border:
                                  state.selectedFilter ==
                                          TourAndTaskFilter.values[index]
                                      ? Border.all(
                                        color: AppColors.textWhiteColor,
                                        width: 2.w,
                                        strokeAlign:
                                            BorderSide.strokeAlignInside,
                                      )
                                      : null,
                              color:
                                  state.selectedFilter ==
                                          TourAndTaskFilter.values[index]
                                      ? AppColors.primaryColor
                                      : AppColors.textWhiteColor,
                            ),
                            child: Row(
                              children: [
                                SvgIcon(
                                  assetPath:
                                      TourAndTaskFilter.values[index].imagePath,
                                  height: 20.h,
                                  width: 20.w,
                                  color:
                                      state.selectedFilter ==
                                              TourAndTaskFilter.values[index]
                                          ? AppColors.textWhiteColor
                                          : AppColors.primaryColor,
                                ),
                                8.horizontalSpace,
                                Text(
                                  TourAndTaskFilter.values[index].displayName,
                                  style:
                                      state.selectedFilter ==
                                              TourAndTaskFilter.values[index]
                                          ? AppTextStyleSU.semiBold16(
                                            AppColors.textWhiteColor,
                                            textHeight: 1.5,
                                          )
                                          : AppTextStyleSU.regular16(
                                            AppColors.primaryColor,
                                            textHeight: 1.5,
                                          ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
