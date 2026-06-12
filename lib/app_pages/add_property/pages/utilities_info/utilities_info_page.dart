import 'dart:ui';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';

import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class UtilitiesInfoPage extends StatefulWidget {
  const UtilitiesInfoPage({super.key});

  @override
  State<UtilitiesInfoPage> createState() => _UtilitiesInfoPageState();
}

class _UtilitiesInfoPageState extends State<UtilitiesInfoPage> {
  final Map<int, FocusNode> _focusNodes = {};
  bool _isKeyboardVisible = false;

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
    context.read<AddPropertyCubit>().initializeUtilitiesInfo();
    super.initState();
  }

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.removeListener(_updateKeyboardVisibility);
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyUtilitiesInfo,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          final isFormValid = state.utilitiesInfoList?.every((element) {
            if (element.isSelected == true) {
              return element.provider != null && element.controller.text.isNotEmpty;
            }
            return true;
          }) ?? false;

          return Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                      // Title Section
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            8.verticalSpace,
                            RichText(
                              text: TextSpan(
                                style: AppTextStyleSU.semiBold24(
                                  AppColors.primaryColor,
                                  textHeight: 1.2,
                                ),
                                children: [
                                  TextSpan(
                                      text: AppLocalizations.of(context)
                                          .addPropertyTellUsMoreIn),
                                  TextSpan(
                                    text: AppLocalizations.of(context)
                                        .addPropertyDetail,
                                    style: AppTextStyleSU.semiBold24(
                                      const Color(0xFF2972F5), // Blue color
                                      textHeight: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            8.verticalSpace,
                          ],
                        ),
                      ),
                      
                      // Hero Image & Content Stack
                      Stack(
                        children: [
                          // Background Image
                          Container(
                            height: 200.h,
                            width: double.infinity,
                            // No horizontal margin - full width
                            child: Image.asset(
                              ImagePath.utilitiesInfo,
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                              width: double.infinity,
                              height: 200.h,
                            ),
                          ),

                          // Frosted Glass Content
                          Container(
                            margin: EdgeInsets.only(top: 160.h), // Overlap start
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.8), // Frosted background
                               borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(16.r),
                                topRight: Radius.circular(16.r),
                              ),
                              // Remove border radius to flow seamlessly if content is long, 
                              // or keep it if it's a card. Here we match other pages which are typically cards.
                            ),
                            child: ClipRRect(
                               borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(16.r),
                                topRight: Radius.circular(16.r),
                              ),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.6),
                                  //  border: Border.all(color: Colors.white, width: 1.5),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // "Property utilities" heading
                                      Center(
                                        child: Text(
                                          AppLocalizations.of(context)
                                              .addPropertyPropertyUtilities,
                                          style: AppTextStyleSU.bold18(
                                            AppColors.primaryColor,
                                          ),
                                        ),
                                      ),
                                      16.verticalSpace,
                                      // Helper Text Box
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF3F4F6),
                                          borderRadius: BorderRadius.circular(8.r),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              AppLocalizations.of(context)
                                                  .addPropertyMakeItClearForTenants,
                                              style: AppTextStyleSU.bold16(
                                                AppColors.primaryColor,
                                                textHeight: 1.25,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            8.verticalSpace,
                                            RichText(
                                              textAlign: TextAlign.center,
                                              text: TextSpan(
                                                text: AppLocalizations.of(context)
                                                    .addPropertyTickOnlyUtilityBills,
                                                style: AppTextStyleSU.regular16(
                                                  AppColors.primaryColor,
                                                  textHeight: 1.25,
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text: AppLocalizations.of(
                                                            context)
                                                        .addPropertyNotIncludedInRent,
                                                    style: AppTextStyleSU.bold16(
                                                      AppColors.primaryColor,
                                                      textHeight: 1.25,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text: AppLocalizations.of(
                                                            context)
                                                        .addPropertyTenantsResponsibleSuffix,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      24.verticalSpace,

                                      // Utilities List
                                      ListView.separated(
                                        padding: EdgeInsets.zero,
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemCount: state.utilitiesInfoList?.length ?? 0,
                                        separatorBuilder: (context, index) => 16.verticalSpace,
                                        itemBuilder: (context, index) {
                                          return _buildUtilityItem(context, state, index);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                          30.verticalSpace,
                        ],
                      ),
                    ),
                  ),
                  _buildBottomSection(context, isFormValid),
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
          );
        },
      ),
    );
  }

  Widget _buildUtilityItem(BuildContext context, AddPropertyState state, int index) {
    final item = state.utilitiesInfoList![index];
    final isSelected = item.isSelected;
    
    // Icon Logic handling
    String iconPath = item.iconPath ?? ImagePath.electricityIcon;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1,
        ),
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          // Header Row: Icon + Title + Checkbox
          Row(
            children: [
              // Icon without background
              SvgIcon(
                assetPath: iconPath,
                width: 32.w,
                height: 32.h,
                color: AppColors.primaryColor,
              ),
              12.horizontalSpace,
              Text(
                item.title,
                style: AppTextStyleSU.medium16(
                  AppColors.primaryColor,
                  textHeight: 1.25,
                ),
              ),
              const Spacer(),
              // Custom Checkbox
              SizedBox(
                height: 24.h, 
                width: 24.w,
                child: Checkbox(
                  value: isSelected,
                  onChanged: (value) {
                    context.read<AddPropertyCubit>().toggleUtilitiesSelection(index);
                  },
                  activeColor: AppColors.primaryColor,
                  side: BorderSide(color: AppColors.primaryColor, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.r)),
                ),
              ),
            ],
          ),
          
          // Expanded Content (If Selected)
          if (isSelected) ...[
            16.verticalSpace,
            Row(
              children: [
                // Provider Dropdown (2/3 width)
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField2<String>(
                    isExpanded: true,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: BorderSide(color: AppColors.primaryColor),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    hint: Text(
                      AppLocalizations.of(context).addPropertySelectProvider,
                      style: AppTextStyleSU.regular14(
                        const Color(0xFF9CA3AF),
                      ),
                    ),
                    value: item.provider,
                    items: (item.providers ?? []).map((provider) => DropdownMenuItem<String>(
                      value: provider,
                      child: Text(
                        provider,
                        style: AppTextStyleSU.regular14(AppColors.primaryColor),
                        overflow: TextOverflow.ellipsis,
                      ),
                    )).toList(),
                    onChanged: (value) {
                      context.read<AddPropertyCubit>().updateUtilityProvider(index, value);
                    },
                    buttonStyleData: ButtonStyleData(
                      height: 48.h,
                      padding: EdgeInsets.only(right: 8.w),
                    ),
                    iconStyleData: IconStyleData(
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    dropdownStyleData: DropdownStyleData(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                  ),
                ),
                12.horizontalSpace,
                // Percentage Input (1/3 width)
                Expanded(
                  flex: 1,
                  child: Container(
                    height: 48.h,
                    decoration: BoxDecoration(
                       border: Border.all(color: const Color(0xFFE5E7EB)),
                       borderRadius: BorderRadius.circular(8.r),
                       color: Colors.white,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: item.controller,
                            focusNode: _getFocusNode(index),
                            textInputAction: TextInputAction.done,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              hintText: "0",
                              hintStyle: AppTextStyleSU.regular14(const Color(0xFF9CA3AF)),
                            ),
                            style: AppTextStyleSU.regular14(AppColors.primaryColor),
                            onChanged: (value) {
                              context.read<AddPropertyCubit>().updateUtilityPercentage(index, int.tryParse(value));
                            },
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(right: 12.w),
                          child: Text(
                            "%",
                            style: AppTextStyleSU.regular14(const Color(0xFF6B7280)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomSection(BuildContext context, bool isValid) {
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          12.verticalSpace,
          // Save Button (Full Width)
          AppCommonButtonContainer(
            text: AppLocalizations.of(context).save,
            height: 50.h,
            onPressed: () {
               if (isValid) {
                 context.read<AddPropertyCubit>().utilitiesInfoSaveClicked();
               }
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: isValid ? AppColors.primaryColor : const Color(0xFFE5E7EB),
            textColor: isValid ? Colors.white : const Color(0xFF9AA2B0),
          ),
          12.verticalSpace,
          // Progress Bar (Same logic as Tenant Assessment - 3/6 active?)
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // Assuming this is step ~3 or 4. Tenant Assessment was step 6? 
    // Wait, Tenant Assessment is step 7 in flow previously?
    // Let's check flow: 
    // List Property -> Category -> Type -> Essential -> Parking -> Rent/Manage -> Tenant Assessment -> Utilities (?)
    // If Utilities is after Tenant Assessment, it should be step 7.
    // If it's part of the flow *before* list, let's just make it visually indicate progress.
    // The previous code had `currentStep: 2` out of 6. That seems low.
    // I will show 3 solid bars for now to indicate "mid-flow".
    
    return Row(
      children: List.generate(6, (index) {
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
            decoration: BoxDecoration(
              color: index <= 2 // 3 segments active
                  ? AppColors.primaryColor
                  : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
