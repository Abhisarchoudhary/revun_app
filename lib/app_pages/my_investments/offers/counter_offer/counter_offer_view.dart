import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart' as intl;
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';

enum CounterOfferType { tenants, owners }

class _CounterSectionConfig {
  final String title;
  final ValueNotifier<bool> isEditing;
  final Widget Function(TextEditingController controller) buildField;
  final String infoTextKey;
  final String infoText;
  final TextEditingController controller;

  _CounterSectionConfig({
    required this.title,
    required this.isEditing,
    required this.buildField,
    required this.infoTextKey,
    required this.infoText,
    required this.controller,
  });
}

class CounterOfferView extends StatefulWidget {
  final CounterOfferType counterOfferType;
  final VoidCallback onNextPressed;

  /// The other party's current offer values, shown in the read-only info boxes
  /// under each section. When null they fall back to placeholder copy so older
  /// callers keep rendering. Pass already-formatted strings (e.g. "  \$2,400 /
  /// month") — the leading spaces separate them from the static label.
  final String? currentRent;
  final String? currentMoveInDate;
  final String? currentLeaseTerm;
  final String? currentRequest;

  const CounterOfferView(
    this.onNextPressed,
    this.counterOfferType, {
    super.key,
    this.currentRent,
    this.currentMoveInDate,
    this.currentLeaseTerm,
    this.currentRequest,
  });

  static Route route({
    required VoidCallback onNextPressed,
    required CounterOfferType counterOfferType,
    String? currentRent,
    String? currentMoveInDate,
    String? currentLeaseTerm,
    String? currentRequest,
  }) {
    return MaterialPageRoute(
      builder: (_) => CounterOfferView(
        onNextPressed,
        counterOfferType,
        currentRent: currentRent,
        currentMoveInDate: currentMoveInDate,
        currentLeaseTerm: currentLeaseTerm,
        currentRequest: currentRequest,
      ),
      settings: RouteSettings(name: "/counter_offer_screen"),
    );
  }

  @override
  State<CounterOfferView> createState() => _CounterOfferViewState();
}

class _CounterOfferViewState extends State<CounterOfferView> {
  final ValueNotifier<int> _counterUpdate = ValueNotifier(0);

  final ValueNotifier<bool> _isSubmitEnabled = ValueNotifier(false);
  final FocusNode _rentFocus = FocusNode();
  final FocusNode _requestFocus = FocusNode();
  bool _isKeyboardVisible = false;
  late final List<_CounterSectionConfig> sections = [
    _CounterSectionConfig(
      title: "Monthly Rent",
      isEditing: ValueNotifier(false),
      buildField: (controller) => _buildRentField(controller),
      infoTextKey:
          "${widget.counterOfferType == CounterOfferType.tenants ? "Tenants" : "Owners"} current offer:",
      infoText: widget.currentRent ?? "  \$2,400 / month",
      controller: TextEditingController(),
    ),
    _CounterSectionConfig(
      title: "Move-in Date",
      isEditing: ValueNotifier(false),
      buildField: (controller) => _buildMoveInField(controller),
      infoTextKey:
          "${widget.counterOfferType == CounterOfferType.tenants ? "Tenants" : "Owners"} current move-in date:",
      infoText: widget.currentMoveInDate ?? "  March 1, 2026",
      controller: TextEditingController(),
    ),
    _CounterSectionConfig(
      title: "Lease Term",
      isEditing: ValueNotifier(false),
      buildField: (controller) => _buildLeaseField(controller),
      infoTextKey:
          "${widget.counterOfferType == CounterOfferType.tenants ? "Tenants" : "Owners"} current term:",
      infoText: widget.currentLeaseTerm ?? "  12 Months",
      controller: TextEditingController(),
    ),
    _CounterSectionConfig(
      title: "Requests",
      isEditing: ValueNotifier(false),
      buildField: (controller) => _buildRequestField(controller),
      infoTextKey:
          "${widget.counterOfferType == CounterOfferType.tenants ? "Tenants" : "Owners"} current request:",
      infoText: widget.currentRequest ??
          "\n\nBlinds must be installed in all rooms, and the property should be professionally cleaned.",
      controller: TextEditingController(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _validateSections();
    });
    _rentFocus.addListener(() => _scrollFocusedIntoView(_rentFocus));
    _requestFocus.addListener(() => _scrollFocusedIntoView(_requestFocus));
    _rentFocus.addListener(_onFocusChanged);
    _requestFocus.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final visible = _rentFocus.hasFocus || _requestFocus.hasFocus;
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  void _scrollFocusedIntoView(FocusNode node) {
    if (!node.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = node.context;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 300),
        alignment: 0.5,
      );
    });
  }

  @override
  void dispose() {
    _rentFocus.removeListener(_onFocusChanged);
    _requestFocus.removeListener(_onFocusChanged);
    _rentFocus.dispose();
    _requestFocus.dispose();
    for (final s in sections) {
      s.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(title: AppLocalizations.of(context).counterOfferTitle),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 90.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                12.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: RichText(
                    text: TextSpan(
                      text: AppLocalizations.of(context).counterOfferMakeYourCounter,
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context).counterOfferWord,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.blueSegment,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                12.verticalSpace,
                Image.asset(
                  "assets/images/tour_settings.png",
                  width: getScreenWidth(),
                  height: 200,
                  fit: BoxFit.cover,
                ),
                32.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: RichText(
                    text: TextSpan(
                      text:
                          "Review the ${widget.counterOfferType == CounterOfferType.tenants ? "tenant" : "owner"}'s offer below and make your changes. You can counter the ",
                      style: AppTextStyleSU.regular16(
                        AppColors.secondaryText,
                      ).copyWith(height: 1.5),
                      children: [
                        TextSpan(
                          text: "rent, ",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.secondaryText,
                          ).copyWith(height: 1.5),
                        ),
                        TextSpan(
                          text: "move-in date, ",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.secondaryText,
                          ).copyWith(height: 1.5),
                        ),
                        TextSpan(
                          text: "lease term, ",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.secondaryText,
                          ).copyWith(height: 1.5),
                        ),
                        TextSpan(
                          text:
                              "and any requests before sending your counter offer.",
                          style: AppTextStyleSU.regular16(
                            AppColors.secondaryText,
                          ).copyWith(height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 32.h),
                Column(
                  children: List.generate(sections.length, (index) {
                    final section = sections[index];
                    return ValueListenableBuilder<bool>(
                      valueListenable: section.isEditing,
                      builder: (context, isEditing, _) {
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == sections.length - 1 ? 0 : 32.h,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionTitle(
                                title: section.title,
                                isEditing: isEditing,
                                onTap:
                                    () => section.isEditing.value = !isEditing,
                              ),
                              26.verticalSpace,
                              if (isEditing)
                                section.buildField(section.controller),
                              if (isEditing) 16.verticalSpace,
                              _infoBox(section.infoTextKey, section.infoText),
                            ],
                          ),
                        );
                      },
                    );
                  }),
                ),
                16.verticalSpace,
              ],
            ),
          ),
          Positioned(left: 0, right: 0, bottom: 0, child: _nextButton()),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: [_rentFocus, _requestFocus]),
            ),
        ],
      ),
    );
  }

  Widget _nextButton() {
    return Container(
      color: AppColors.textWhiteColor,
      child: SafeArea(
        top: false,
        child: ValueListenableBuilder<bool>(
          valueListenable: _isSubmitEnabled,
          builder: (context, enabled, _) {
            return GestureDetector(
              onTap: enabled ? widget.onNextPressed : null,
              child: Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                height: 50.h,
                decoration: BoxDecoration(
                  color:
                      enabled
                          ? AppColors.newPrimaryColor
                          : AppColors.disableButtonColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  AppLocalizations.of(context).next,
                  style: AppTextStyleSU.semiBold18(
                    enabled
                        ? AppColors.textWhiteColor
                        : AppColors.disableButtonTextColor,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _validateSections() {
    for (var section in sections) {
      section.controller.addListener(_recomputeEnabled);
    }
    _recomputeEnabled();
  }

  Widget _sectionTitle({
    required String title,
    required bool isEditing,
    required VoidCallback onTap,
  }) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.w),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyleSU.semiBold18(AppColors.primaryColor)),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Row(
            children: [
              SvgPicture.string(
                isEditing
                    ? '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_29058_203733)">
<path d="M5.33203 8.0026H10.6654M14.6654 8.0026C14.6654 11.6845 11.6806 14.6693 7.9987 14.6693C4.3168 14.6693 1.33203 11.6845 1.33203 8.0026C1.33203 4.32071 4.3168 1.33594 7.9987 1.33594C11.6806 1.33594 14.6654 4.32071 14.6654 8.0026Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_29058_203733">
<rect width="16" height="16" fill="white"/>
</clipPath>
</defs>
</svg>
'''
                    : '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M1.33203 9.33333C1.33203 9.33333 1.41291 9.8995 3.75606 12.2426C6.0992 14.5858 9.89819 14.5858 12.2413 12.2426C13.0715 11.4125 13.6076 10.3995 13.8495 9.33333M1.33203 9.33333V13.3333M1.33203 9.33333H5.33203M14.6654 6.66667C14.6654 6.66667 14.5845 6.10051 12.2413 3.75736C9.89819 1.41421 6.0992 1.41421 3.75606 3.75736C2.92587 4.58754 2.38983 5.60048 2.14792 6.66667M14.6654 6.66667V2.66667M14.6654 6.66667H10.6654" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
              8.horizontalSpace,
              Text(
                isEditing
                    ? AppLocalizations.of(context).cancel
                    : AppLocalizations.of(context).counterOfferChange,
                style: AppTextStyleSU.regular16(
                  isEditing ? AppColors.primaryColor : AppColors.blueSegment,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildRentField(TextEditingController controller) {
    return _inputField(
      height: 50.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text("CA", style: AppTextStyleSU.regular18(AppColors.subTextColor)),
          Expanded(
            child: SizedBox(
              height: 44,
              child: TextField(
                controller: controller,
                focusNode: _rentFocus,
                keyboardType: TextInputType.number,
                onChanged: (_) => _recomputeEnabled(),
                style: AppTextStyleSU.regular20(AppColors.primaryColor),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.only(left: 12.w, bottom: 11.h),
                  hintText: AppLocalizations.of(context).counterOfferRentHint,
                  hintStyle: AppTextStyleSU.regular18(
                    AppColors.activeBorderColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _recomputeEnabled() {
    _isSubmitEnabled.value = sections.any(
      (s) => s.controller.text.trim().isNotEmpty,
    );
  }

  Widget _buildMoveInField(TextEditingController controller) {
    return _inputField(
      height: 50.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          final picked = await showCustomDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 365)),
          );
          if (picked != null) {
            controller.text = intl.DateFormat(
              'EEE, MMM, d yyyy',
            ).format(picked);
          }
        },
        child: Row(
          children: [
            Expanded(
              child: TextField(
                enabled: false,
                controller: controller,
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).counterOfferMoveInHint,
                  hintStyle: AppTextStyleSU.regular18(
                    AppColors.activeBorderColor,
                  ),
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.only(bottom: 12.h),
                ),
              ),
            ),
            SvgPicture.string(
              '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M25 12.8H7M25 12.8V21.2C25 22.8802 25 23.7202 24.673 24.362C24.3854 24.9265 23.9265 25.3854 23.362 25.673C22.7202 26 21.8802 26 20.2 26H11.8C10.1198 26 9.27976 26 8.63803 25.673C8.07354 25.3854 7.6146 24.9265 7.32698 24.362C7 23.7202 7 22.8802 7 21.2V12.8M25 12.8C25 11.1198 25 10.2798 24.673 9.63803C24.3854 9.07354 23.9265 8.6146 23.362 8.32698C22.7202 8 21.8802 8 20.2 8H11.8C10.1198 8 9.27976 8 8.63803 8.32698C8.07354 8.6146 7.6146 9.07354 7.32698 9.63803C7 10.2798 7 11.1198 7 12.8M20 6V8M12 6V8" stroke="#6A7282" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11 16.5C11.155 16.5 11.2643 16.5473 11.3604 16.6426C11.4543 16.7359 11.501 16.8424 11.5 16.9961C11.4989 17.155 11.4506 17.2668 11.3564 17.3623C11.2663 17.4537 11.1598 17.5007 11.002 17.5H11C10.8431 17.5 10.7354 17.4523 10.6426 17.3594C10.5487 17.2652 10.5004 17.156 10.5 16.999C10.4996 16.844 10.5467 16.7363 10.6406 16.6426C10.7358 16.5477 10.8449 16.5 11 16.5Z" stroke="#6A7282"/>
<path d="M16 16.5C16.155 16.5 16.2643 16.5473 16.3604 16.6426C16.4543 16.7359 16.501 16.8424 16.5 16.9961C16.4989 17.155 16.4506 17.2668 16.3564 17.3623C16.2663 17.4537 16.1598 17.5007 16.002 17.5H16C15.8431 17.5 15.7354 17.4523 15.6426 17.3594C15.5487 17.2652 15.5004 17.156 15.5 16.999C15.4996 16.844 15.5467 16.7363 15.6406 16.6426C15.7358 16.5477 15.8449 16.5 16 16.5Z" stroke="#6A7282"/>
<path d="M21 16.5C21.155 16.5 21.2643 16.5473 21.3604 16.6426C21.4543 16.7359 21.501 16.8424 21.5 16.9961C21.4989 17.155 21.4506 17.2668 21.3564 17.3623C21.2663 17.4537 21.1598 17.5007 21.002 17.5H21C20.8431 17.5 20.7354 17.4523 20.6426 17.3594C20.5487 17.2652 20.5004 17.156 20.5 16.999C20.4996 16.844 20.5467 16.7363 20.6406 16.6426C20.7358 16.5477 20.8449 16.5 21 16.5Z" stroke="#6A7282"/>
</svg>
''',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaseField(TextEditingController controller) {
    return _inputField(
      height: 50.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 15.h),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          final selectedMonth = await showModalBottomSheet<int>(
            context: context,
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
            builder: (context) {
              return SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: Text(
                        AppLocalizations.of(context).counterOfferLeaseSheetTitle,
                        style: AppTextStyleSU.semiBold18(
                          AppColors.primaryColor,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        itemCount: 24,
                        itemBuilder: (context, index) {
                          final month = index + 1;
                          return Center(
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context, month);
                              },
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 5.h),
                                child: Text(
                                  month == 1 ? "$month month" : "$month months",
                                  textAlign: TextAlign.center,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                        separatorBuilder: (context, index) {
                          return Divider(
                            thickness: 0.5,
                            color: AppColors.activeBorderColor,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );

          if (selectedMonth != null) {
            controller.text =
                selectedMonth == 1
                    ? "$selectedMonth month"
                    : "$selectedMonth months";
          }
        },
        child: Row(
          children: [
            Expanded(
              child: TextField(
                enabled: false,
                controller: controller,
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).counterOfferLeaseHint,
                  hintStyle: AppTextStyleSU.regular18(
                    AppColors.activeBorderColor,
                  ),
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.only(bottom: 10.h),
                ),
              ),
            ),
            SvgPicture.string(
              '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5 7.91406L10 12.9141L15 7.91406" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestField(TextEditingController controller) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(color: AppColors.lightGrayBorderColor, width: 1.5),
    );
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 144.h,
      width: getScreenWidth() - 32,
      child: Stack(
        children: [
          TextField(
            controller: controller,
            focusNode: _requestFocus,
            maxLines: null,
            expands: true,
            onChanged: (value) {
              _counterUpdate.value = value.length;
              _recomputeEnabled();
            },
            maxLength: 500,
            textAlign: TextAlign.left,
            textAlignVertical: TextAlignVertical.top,
            style: AppTextStyleSU.regular16(AppColors.primaryColor),
            decoration: InputDecoration(
              counter: _buildCharacterCounter(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              enabledBorder: border,
              border: border,
              focusedBorder: border,
              hintText:
                  "Add anything you'd like changed, added,\nor removed from the ${widget.counterOfferType == CounterOfferType.tenants ? "tenant" : "owner"}'s offer\n(optional).",
              hintStyle: AppTextStyleSU.regular16(
                AppColors.activeBorderColor,
              ).copyWith(height: 1.2),
            ),
          ),
          Positioned(
            bottom: 24,
            right: 2.5,
            child: SvgPicture.string(
              '''<svg width="12" height="12" viewBox="0 0 12 12" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M0.75 9.23438L9.23528 0.749094M4.99264 9.23438L9.23528 4.99173M8.17462 10.295L10.2959 8.17371" stroke="#727B8C" stroke-width="1.5" stroke-linecap="round"/>
</svg>
''',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterCounter() => ValueListenableBuilder(
    valueListenable: _counterUpdate,
    builder: (context, value, child) {
      return Container(
        height: 20.h,
        padding: EdgeInsets.only(top: 4.h, left: 2.w),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "${_counterUpdate.value}/500 characters",
            style: AppTextStyleSU.regular14(AppColors.secondaryText),
          ),
        ),
      );
    },
  );

  Widget _inputField({
    required Widget child,
    double? height,
    EdgeInsetsGeometry? padding,
  }) => Container(
    height: height,
    margin: EdgeInsets.symmetric(horizontal: 16.w),
    padding: padding ?? EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
    decoration: BoxDecoration(
      color: AppColors.textWhiteColor,
      borderRadius: BorderRadius.circular(8.r),
      border: Border.all(color: AppColors.lightGrayBorderColor, width: 1.5),
    ),
    alignment: Alignment.centerLeft,
    child: child,
  );

  Widget _infoBox(String key, String text) => Container(
    width: double.infinity,
    margin: EdgeInsets.symmetric(horizontal: 16.w),
    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
    decoration: BoxDecoration(
      color: AppColors.dividerColor,
      borderRadius: BorderRadius.circular(10.r),
    ),
    child: RichText(
      text: TextSpan(
        text: key,
        style: AppTextStyleSU.regular16(AppColors.subTextColor),
        children: [
          TextSpan(
            text: text,
            style: AppTextStyleSU.semiBold14(
              AppColors.subTextColor,
            ).copyWith(height: 1.1),
          ),
        ],
      ),
    ),
  );
}
