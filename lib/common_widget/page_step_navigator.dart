import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/add_property/add_property_state.dart';
import 'package:rypm_app/theme/app_colors.dart';

/// Page step item data model
class PageStepItem {
  final String label;
  final PageStepStatus status;
  final DetailedInfoStep stepEnum;

  const PageStepItem({
    required this.label,
    required this.status,
    required this.stepEnum,
  });
}

/// Status of each step in the navigator
enum PageStepStatus {
  notVisited, // Grey - not visited or just skipped
  completed, // Blue (light weight) - page completed
  current, // Blue (bold) + underline - current page
}

/// A horizontal scrollable navigation widget that shows progress
/// through the property detail flow (Living Room → Parking Space).
///
/// Features:
/// - Scrollable but NOT tappable
/// - Auto-scrolls to current step on page load
/// - Grey for not visited/skipped pages
/// - Primary blue (light weight) for completed pages
/// - Primary blue (bold) + underline for current page
class PageStepNavigator extends StatefulWidget {
  final DetailedInfoStep currentStep;
  final AddPropertyState state;
  final bool isEditMode;

  const PageStepNavigator({
    super.key,
    required this.currentStep,
    required this.state,
    this.isEditMode = false,
  });

  @override
  State<PageStepNavigator> createState() => _PageStepNavigatorState();
}

class _PageStepNavigatorState extends State<PageStepNavigator> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _itemKeys = {};

  static const double _separatorWidth = 24.0;
  static const double _horizontalPadding = 16.0;

  // Track if we've attempted scroll to prevent duplicate animations
  bool _hasScrolled = false;

  @override
  void initState() {
    super.initState();
    _scheduleScroll();
  }

  @override
  void didUpdateWidget(PageStepNavigator oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Trigger scroll when step changes (handles navigation between pages)
    if (oldWidget.currentStep != widget.currentStep) {
      _hasScrolled = false;
      _scheduleScroll();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Schedule scroll after frame is rendered
  void _scheduleScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentStepWithRetry();
    });
  }

  /// Scroll with multiple retry mechanism for late steps where maxScrollExtent may be 0 initially
  void _scrollToCurrentStepWithRetry() {
    if (_hasScrolled) return;
    _hasScrolled = true;

    _scrollToCurrentStep();

    // For late steps (Parking, Outdoor, Recreational), add multiple retries
    // because maxScrollExtent may not be ready until layout fully settles
    if (_shouldScrollToEnd()) {
      // Retry at increasing intervals: 100ms, 300ms, 500ms
      for (final delay in [100, 300, 500]) {
        Future.delayed(Duration(milliseconds: delay), () {
          if (_scrollController.hasClients && mounted) {
            final maxScroll = _scrollController.position.maxScrollExtent;
            final currentOffset = _scrollController.offset;

            // If we're supposed to be at the end but aren't there yet, scroll
            if (maxScroll > 0 && currentOffset < maxScroll - 10) {
              _scrollController.animateTo(
                maxScroll,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
          }
        });
      }
    }
  }

  /// Check if current step should scroll to end of list
  /// Check if current step should scroll to end of list
  /// Only for the LAST two items that need to be at the end
  bool _shouldScrollToEnd() {
    return widget.currentStep == DetailedInfoStep.outdoorAmenities ||
        widget.currentStep == DetailedInfoStep.recreationalAmenities;
  }

  GlobalKey _getKeyForIndex(int index) {
    if (!_itemKeys.containsKey(index)) {
      _itemKeys[index] = GlobalKey();
    }
    return _itemKeys[index]!;
  }

  /// Calculate the width of a text label
  double _getTextWidth(String text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    return textPainter.width;
  }

  void _scrollToCurrentStep() {
    if (!_scrollController.hasClients) return;

    final steps = _buildSteps();
    final currentIndex = steps.indexWhere(
      (step) => step.status == PageStepStatus.current,
    );

    if (currentIndex < 0) return;

    // For late steps, scroll to end
    if (_shouldScrollToEnd()) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      if (maxScroll > 0) {
        _scrollController.animateTo(
          maxScroll,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
      return;
    }

    // For other steps, center the current item
    double offsetToCurrentItem = _horizontalPadding;
    for (int i = 0; i < currentIndex; i++) {
      offsetToCurrentItem += _getTextWidth(steps[i].label);
      offsetToCurrentItem += _separatorWidth;
    }

    // Get current item width - try GlobalKey first, fallback to text measurement
    double currentItemWidth = _getTextWidth(steps[currentIndex].label);
    final key = _itemKeys[currentIndex];
    if (key?.currentContext != null) {
      final RenderBox? renderBox =
          key!.currentContext!.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        currentItemWidth = renderBox.size.width;
      }
    }

    // Calculate offset to CENTER the current item
    final screenWidth = MediaQuery.of(context).size.width;
    final centerOffset =
        offsetToCurrentItem + (currentItemWidth / 2) - (screenWidth / 2);

    // Clamp to valid scroll range
    final maxScroll = _scrollController.position.maxScrollExtent;
    final clampedOffset = centerOffset.clamp(0.0, maxScroll);

    // Smooth animation with easeOut curve
    _scrollController.animateTo(
      clampedOffset,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = _buildSteps();

    return SizedBox(
      height: 40.h,
      child: ListView.separated(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        // Extra trailing padding allows last items to scroll fully into view
        padding: EdgeInsets.only(left: 16.w, right: 100.w),
        physics: const BouncingScrollPhysics(),
        itemCount: steps.length,
        separatorBuilder: (context, index) => SizedBox(width: 24.w),
        itemBuilder: (context, index) {
          final step = steps[index];
          return _buildStepItem(step, index);
        },
      ),
    );
  }

  Widget _buildStepItem(PageStepItem step, int index) {
    Color textColor;
    FontWeight fontWeight;
    bool showUnderline;

    switch (step.status) {
      case PageStepStatus.notVisited:
        textColor = const Color(0xFF99A1AF);
        fontWeight = FontWeight.w400;
        showUnderline = false;
        break;
      case PageStepStatus.completed:
        textColor = AppColors.primaryColor;
        fontWeight = FontWeight.w400;
        showUnderline = false;
        break;
      case PageStepStatus.current:
        textColor = AppColors.primaryColor;
        fontWeight = FontWeight.w600;
        showUnderline = true;
        break;
    }

    return Container(
      key: _getKeyForIndex(index),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              step.label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: fontWeight,
                color: textColor,
                height: 1.4,
              ),
            ),
            if (showUnderline) ...[
              SizedBox(height: 4.h),
              Container(
                height: 2.h,
                width: _calculateTextWidth(step.label, fontWeight),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(1.r),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  double _calculateTextWidth(String text, FontWeight fontWeight) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: 14.sp, fontWeight: fontWeight),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    return textPainter.width;
  }

  List<PageStepItem> _buildSteps() {
    final List<PageStepItem> steps = [];

    // 1. Living Room
    steps.add(
      PageStepItem(
        label: 'Living Room',
        status: _getStepStatus(DetailedInfoStep.livingRoom),
        stepEnum: DetailedInfoStep.livingRoom,
      ),
    );

    // 2. Kitchen
    steps.add(
      PageStepItem(
        label: 'Kitchen',
        status: _getStepStatus(DetailedInfoStep.kitchen),
        stepEnum: DetailedInfoStep.kitchen,
      ),
    );

    // 3. Bedrooms (dynamic based on selection)
    final bedroomString =
        widget.state.essentialInfoData?.selectedNumberOfBedrooms ?? '1';
    final bedroomCount = int.tryParse(bedroomString.split(' ').first) ?? 1;

    for (int i = 1; i <= bedroomCount; i++) {
      final isCurrentBedroom =
          widget.currentStep == DetailedInfoStep.bedroom &&
          widget.state.currentBedroomIndex == i;
      // Check if this specific bedroom was filled (exists in list with data)
      final bedroomData =
          (widget.state.bedroomInfoStateList?.length ?? 0) >= i
              ? widget.state.bedroomInfoStateList![i - 1]
              : null;
      final isCompletedBedroom =
          bedroomData != null &&
          (bedroomData.flooringType != null ||
              bedroomData.closets != null ||
              bedroomData.fireplaceType != null ||
              bedroomData.hasWindow != null);

      PageStepStatus status;
      if (isCurrentBedroom) {
        status = PageStepStatus.current;
      } else if (isCompletedBedroom) {
        status = PageStepStatus.completed;
      } else {
        status = PageStepStatus.notVisited;
      }

      steps.add(
        PageStepItem(
          label: bedroomCount == 1 ? 'Bedroom' : 'Bedroom $i',
          status: status,
          stepEnum: DetailedInfoStep.bedroom,
        ),
      );
    }

    // 4. Den (if selected)
    final hasDen = widget.state.essentialInfoData?.hasDen == true;
    if (hasDen) {
      steps.add(
        PageStepItem(
          label: 'Den',
          status: _getStepStatus(DetailedInfoStep.den),
          stepEnum: DetailedInfoStep.den,
        ),
      );
    }

    // 5. Bathrooms (dynamic based on selection)
    final bathroomString =
        widget.state.essentialInfoData?.selectedNumberOfBathrooms ?? '1';
    final bathroomCount = int.tryParse(bathroomString) ?? 1;

    for (int i = 1; i <= bathroomCount; i++) {
      final isCurrentBathroom =
          widget.currentStep == DetailedInfoStep.bathroom &&
          widget.state.currentBathroomIndex == i;
      // Check if this specific bathroom was filled (exists in list with data)
      final bathroomData =
          (widget.state.bathroomInfoStateList?.length ?? 0) >= i
              ? widget.state.bathroomInfoStateList![i - 1]
              : null;
      final isCompletedBathroom =
          bathroomData != null &&
          (bathroomData.showerType != null ||
              bathroomData.counterTop != null ||
              bathroomData.hasWindow != null ||
              bathroomData.lastRenovatedYear != null);

      PageStepStatus status;
      if (isCurrentBathroom) {
        status = PageStepStatus.current;
      } else if (isCompletedBathroom) {
        status = PageStepStatus.completed;
      } else {
        status = PageStepStatus.notVisited;
      }

      steps.add(
        PageStepItem(
          label: bathroomCount == 1 ? 'Bathroom' : 'Bathroom $i',
          status: status,
          stepEnum: DetailedInfoStep.bathroom,
        ),
      );
    }

    // 6. Laundry & HVAC
    steps.add(
      PageStepItem(
        label: 'Laundry & HVAC',
        status: _getStepStatus(DetailedInfoStep.laundry),
        stepEnum: DetailedInfoStep.laundry,
      ),
    );

    // 7. Parking Space
    steps.add(
      PageStepItem(
        label: 'Parking & transportation',
        status: _getStepStatus(DetailedInfoStep.parkingSpace),
        stepEnum: DetailedInfoStep.parkingSpace,
      ),
    );

    // 8. Outdoor Amenities
    steps.add(
      PageStepItem(
        label: 'Outdoor Amenities',
        status: _getStepStatus(DetailedInfoStep.outdoorAmenities),
        stepEnum: DetailedInfoStep.outdoorAmenities,
      ),
    );

    // 9. Recreational Amenities
    steps.add(
      PageStepItem(
        label: 'Recreational Amenities',
        status: _getStepStatus(DetailedInfoStep.recreationalAmenities),
        stepEnum: DetailedInfoStep.recreationalAmenities,
      ),
    );

    if (widget.isEditMode) {
      if (_isUnitFeatureStep(widget.currentStep)) {
        return steps.where((s) => _isUnitFeatureStep(s.stepEnum)).toList();
      } else if (_isBuildingFeatureStep(widget.currentStep)) {
        return steps.where((s) => _isBuildingFeatureStep(s.stepEnum)).toList();
      }
    }

    return steps;
  }

  bool _isUnitFeatureStep(DetailedInfoStep step) {
    return step == DetailedInfoStep.livingRoom ||
        step == DetailedInfoStep.kitchen ||
        step == DetailedInfoStep.bedroom ||
        step == DetailedInfoStep.den ||
        step == DetailedInfoStep.bathroom;
  }

  bool _isBuildingFeatureStep(DetailedInfoStep step) {
    return step == DetailedInfoStep.laundry ||
        step == DetailedInfoStep.parkingSpace ||
        step == DetailedInfoStep.outdoorAmenities ||
        step == DetailedInfoStep.recreationalAmenities;
  }

  PageStepStatus _getStepStatus(DetailedInfoStep step) {
    if (step == widget.currentStep) {
      return PageStepStatus.current;
    }

    // Check if this step was actually completed with data
    if (_isStepCompleted(step)) {
      return PageStepStatus.completed;
    }

    return PageStepStatus.notVisited;
  }

  /// Check if a step was actually completed with data (not just skipped)
  bool _isStepCompleted(DetailedInfoStep step) {
    switch (step) {
      case DetailedInfoStep.livingRoom:
        // Living room is completed if detailedInfo has data
        final info = widget.state.detailedInfo;
        return info != null &&
            (info.flooringType != null ||
                info.fireplaceType != null ||
                info.balconyType != null ||
                info.hasWindow != null);

      case DetailedInfoStep.kitchen:
        // Kitchen is completed if kitchenInfoState has data
        final kitchen = widget.state.kitchenInfoState;
        return kitchen != null &&
            (kitchen.counterTop != null ||
                kitchen.flooringType != null ||
                kitchen.lastRenovatedYear != null ||
                kitchen.hasWindow != null);

      case DetailedInfoStep.bedroom:
        // This is handled separately in _buildSteps for each bedroom
        return false;

      case DetailedInfoStep.den:
        // Den is completed if denInfoState has data
        final den = widget.state.denInfoState;
        return den != null &&
            (den.flooringType != null ||
                den.fireplaceType != null ||
                den.closets != null ||
                den.denAsBedroom != null);

      case DetailedInfoStep.bathroom:
        // This is handled separately in _buildSteps for each bathroom
        return false;

      case DetailedInfoStep.laundry:
        // Laundry is completed if any appliance is selected
        final laundry = widget.state.laundryInfoState;
        return laundry != null && (laundry.totalSelectedItems > 0);

      case DetailedInfoStep.parkingSpace:
        // Parking is completed if any item is selected
        final parking = widget.state.parkingInfoState;
        return parking != null && (parking.totalSelectedItems > 0);

      case DetailedInfoStep.outdoorAmenities:
        // Outdoor is completed if any item is selected
        final outdoor = widget.state.outdoorAmenitiesState;
        return outdoor != null && (outdoor.totalSelectedItems > 0);

      case DetailedInfoStep.recreationalAmenities:
        // Recreational is completed if any item is selected
        final recreational = widget.state.recreationalAmenitiesState;
        return recreational != null && (recreational.totalSelectedItems > 0);
    }
  }
}
