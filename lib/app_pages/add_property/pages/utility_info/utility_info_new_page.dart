import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';

class UtilityItem {
  final String name;
  final String iconPath;
  bool isSelected;
  String? provider;
  String? percentage;
  final List<String> providers;
  final GlobalKey textFieldKey = GlobalKey(); // Key for scroll-to-focus

  UtilityItem({
    required this.name,
    required this.iconPath,
    this.isSelected = false,
    this.provider,
    this.percentage,
    required this.providers,
  });
}

class UtilityInfoNewPage extends StatefulWidget {
  /// When true, Save pops back instead of navigating forward
  final bool isEditMode;

  const UtilityInfoNewPage({super.key, this.isEditMode = false});

  @override
  State<UtilityInfoNewPage> createState() => _UtilityInfoNewPageState();
}

class MaxValueFormatter extends TextInputFormatter {
  final int maxValue;

  MaxValueFormatter(this.maxValue);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }
    final int? value = int.tryParse(newValue.text);
    if (value == null || value > maxValue) {
      return oldValue;
    }
    return newValue;
  }
}

class _UtilityInfoNewPageState extends State<UtilityInfoNewPage> {
  final Map<int, GlobalKey> _textFieldKeys = {};
  final Map<int, FocusNode> _focusNodes = {};
  bool _isKeyboardVisible = false;

  GlobalKey _getKeyForIndex(int index) {
    return _textFieldKeys.putIfAbsent(index, () => GlobalKey());
  }

  FocusNode _getFocusNode(int index) {
    return _focusNodes.putIfAbsent(index, () {
      final node = FocusNode();
      node.addListener(_updateKeyboardVisibility);
      return node;
    });
  }

  void _updateKeyboardVisibility() {
    final hasFocus = _focusNodes.values.any((n) => n.hasFocus);
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    if (!widget.isEditMode) {
      context.read<AddPropertyCubit>().initializeUtilitiesInfo();
    } else {
      final state = context.read<AddPropertyCubit>().state;
      if (state.utilitiesInfoList == null || state.utilitiesInfoList!.isEmpty) {
        context.read<AddPropertyCubit>().initializeUtilitiesInfo();
      }
    }
  }

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.removeListener(_updateKeyboardVisibility);
      node.dispose();
    }
    super.dispose();
  }

  bool get _isFormValid {
    final utilities =
        context.read<AddPropertyCubit>().state.utilitiesInfoList ?? [];
    return utilities.any((utility) => utility.isSelected);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddPropertyCubit, AddPropertyState>(
      builder: (context, state) {
        final utilities = state.utilitiesInfoList ?? [];
        return Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: Colors.white,
          appBar: CommonAppbar(
            title: AppLocalizations.of(context).addPropertyUtilitiesInfo,
            onBackPressed: () => Navigator.pop(context),
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: 16.w, top: 16.h),
                      child: _buildTitle(context),
                    ),
                  ),
                  8.verticalSpace,
                  _buildHeroImageWithOverlay(context),
                  Expanded(
                    child: SingleChildScrollView(
                      child: _buildUtilitiesContent(context, utilities),
                    ),
                  ),
                  _buildBottomSection(),
                ],
              ),
              if (_isKeyboardVisible)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  child: KeyboardToolbar(
                    focusNodes: _focusNodes.values.toList(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTitle(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.semiBold24(
          AppColors.primaryColor,
          textHeight: 32 / 24,
        ),
        children: [
          TextSpan(text: AppLocalizations.of(context).addPropertyTellUsMoreIn),
          TextSpan(
            text: AppLocalizations.of(context).addPropertyDetail,
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF2972F5),
              textHeight: 32 / 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImageWithOverlay(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        // Hero Image
        Container(
          height: 180.h,
          width: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(ImagePath.utilityNewImage),
              fit: BoxFit.cover,
            ),
          ),
        ),
        // Gradient & Text Overlay
        Container(
          width: double.infinity,
          height: 80.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withOpacity(0.0),
                Colors.white.withOpacity(0.9),
                Colors.white,
              ],
              stops: const [0.0, 0.7, 1.0],
            ),
          ),
          alignment: Alignment.bottomCenter,
          padding: EdgeInsets.only(bottom: 12.h),
          child: Text(
            AppLocalizations.of(context).addPropertyPropertyUtilities,
            style: AppTextStyleSU.semiBold18(
              AppColors.primaryColor,
              textHeight: 16 / 18,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildUtilitiesContent(
      BuildContext context, List<Utilities> utilities) {
    return Container(
      padding: EdgeInsets.all(16.w),
      color: Colors.white,
      child: Column(
        children: [
          // Info Card
          _buildInfoCard(context),
          16.verticalSpace,
          // Utilities List
          ...utilities.asMap().entries.map(
            (entry) => _buildUtilityItem(context, entry.value, entry.key),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        children: [
          Text(
            AppLocalizations.of(context).addPropertyMakeItClearForTenants,
            style: AppTextStyleSU.semiBold16(
              AppColors.primaryColor,
              textHeight: 20 / 16,
            ),
            textAlign: TextAlign.center,
          ),
          8.verticalSpace,
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
                textHeight: 20 / 16,
              ),
              children: [
                TextSpan(
                    text: AppLocalizations.of(context)
                        .addPropertyTickOnlyUtilityBills),
                TextSpan(
                  text: AppLocalizations.of(context)
                      .addPropertyNotIncludedInRentComma,
                  style: AppTextStyleSU.semiBold16(
                    AppColors.primaryColor,
                    textHeight: 20 / 16,
                  ),
                ),
                TextSpan(
                  text: AppLocalizations.of(context)
                      .addPropertyTenantsResponsibleSuffix,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUtilityItem(
      BuildContext context, Utilities utility, int index) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () {
                context.read<AddPropertyCubit>().toggleUtilitiesSelection(
                  index,
                );
              },
              borderRadius: BorderRadius.circular(12.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Row(
                  children: [
                    Container(
                      width: 40.w,
                      height: 40.h,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      alignment: Alignment.center,
                      child: SvgIcon(
                        assetPath: utility.iconPath,
                        width: 30.w,
                        height: 30.h,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    8.horizontalSpace,
                    Expanded(
                      child: Text(
                        utility.title,
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryColor,
                          textHeight: 16 / 16,
                        ),
                      ),
                    ),
                    _buildCheckbox(utility.isSelected),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child:
                  utility.isSelected
                      ? _buildExpandedSection(context, utility, index)
                      : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckbox(bool isSelected) {
    return Container(
      width: 24.w,
      height: 24.h,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(
          color: isSelected ? AppColors.primaryColor : const Color(0xFF9CA3AF),
          width: 3,
        ),
      ),
      child:
          isSelected
              ? Icon(Icons.check, color: Colors.white, size: 18.sp)
              : null,
    );
  }

  Widget _buildExpandedSection(
      BuildContext context, Utilities utility, int index) {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
      child: Row(
        children: [
          // Provider dropdown
          Expanded(
            flex: 3,
            child: Container(
              height: 40.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: utility.provider,
                  hint: Text(
                    AppLocalizations.of(context).addPropertyProvider,
                    style: AppTextStyleSU.regular14(const Color(0xFF9AA2B0)),
                  ),
                  isExpanded: true,
                  menuMaxHeight: 250.h, // Show ~5-6 items with scroll
                  icon: Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.primaryColor,
                    size: 20.sp,
                  ),
                  items:
                      (utility.providers ?? []).map((String option) {
                        return DropdownMenuItem<String>(
                          value: option,
                          child: Text(
                            option,
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                  onChanged: (value) {
                    context.read<AddPropertyCubit>().updateUtilityProvider(
                      index,
                      value,
                    );
                  },
                ),
              ),
            ),
          ),
          8.horizontalSpace,
          // Percentage input
          Expanded(
            flex: 2,
            child: Container(
              height: 40.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
              ),
              child: Row(
                key: _getKeyForIndex(index),
                children: [
                  Expanded(
                    child: Focus(
                      onFocusChange: (hasFocus) {
                        if (hasFocus) {
                          Future.delayed(const Duration(milliseconds: 300), () {
                            final ctx = _getKeyForIndex(index).currentContext;
                            if (ctx != null) {
                              Scrollable.ensureVisible(
                                ctx,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                                alignmentPolicy:
                                    ScrollPositionAlignmentPolicy
                                        .keepVisibleAtEnd,
                              );
                            }
                          });
                        }
                      },
                      child: TextField(
                        focusNode: _getFocusNode(index),
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                          MaxValueFormatter(100),
                        ],
                        style: AppTextStyleSU.regular14(AppColors.primaryColor),
                        decoration: InputDecoration(
                          hintText:
                              AppLocalizations.of(context).addPropertyIncluded,
                          hintStyle: const TextStyle(
                            fontFamily: 'Helvetica',
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF9AA2B0),
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                        ),
                        onChanged: (value) {
                          final intVal = int.tryParse(value);
                          context
                              .read<AddPropertyCubit>()
                              .updateUtilityPercentage(index, intVal);
                        },
                      ),
                    ),
                  ),
                  4.horizontalSpace,
                  Text(
                    "%",
                    style: AppTextStyleSU.semiBold14(AppColors.primaryColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          12.verticalSpace,
          // Save Button
          AppCommonButtonContainer(
            text: AppLocalizations.of(context).save,
            height: 50.h,
            onPressed:
                _isFormValid
                    ? () {
                      if (widget.isEditMode) {
                        context
                            .read<AddPropertyCubit>()
                            .utilitiesInfoSaveClicked(isEditMode: true);
                      } else {
                        context
                            .read<AddPropertyCubit>()
                            .utilitiesInfoSaveClicked(isEditMode: false);
                      }
                    }
                    : () {},
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor:
                _isFormValid ? AppColors.primaryColor : const Color(0xFFE5E7EB),
            textColor: _isFormValid ? Colors.white : const Color(0xFF9AA2B0),
          ),
          if (!widget.isEditMode) ...[
            12.verticalSpace,
            // Progress Bar
            _buildProgressBar(),
            16.verticalSpace,
          ],
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // 2 segments full (progress bar shows 2/6)
    return Row(
      children: List.generate(6, (index) {
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
            decoration: BoxDecoration(
              color:
                  index < 2 ? AppColors.primaryColor : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
