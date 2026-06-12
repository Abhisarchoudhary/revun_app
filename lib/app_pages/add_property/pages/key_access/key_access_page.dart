import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/pages/key_access/keys_provided_page.dart';

class KeyAccessPage extends StatefulWidget {
  final bool isEditMode;

  const KeyAccessPage({super.key, this.isEditMode = false});

  @override
  State<KeyAccessPage> createState() => _KeyAccessPageState();
}

class _KeyAccessPageState extends State<KeyAccessPage> {
  String? _selectedLocation;
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _codeFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _codeFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  final List<String> _locationOptions = [
    'Owner',
    'Door Code',
    'Front desk',
    'Lockbox',
  ];

  // Code field is shown only for Door Code and Lockbox
  bool get _showCodeField =>
      _selectedLocation == 'Door Code' || _selectedLocation == 'Lockbox';

  // Next is enabled based on selection:
  // - Owner / Front desk: just selecting is enough
  // - Door Code / Lockbox: also need a code
  bool get _isNextEnabled {
    if (_selectedLocation == null) return false;
    if (_showCodeField) {
      return _codeController.text.isNotEmpty;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    _codeFocusNode.addListener(_updateKeyboardVisibility);
    final state = context.read<AddPropertyCubit>().state.keyAccessState;

    // Check if we need to initialize the keys list
    if (state == null ||
        state.keysProvided == null ||
        state.keysProvided!.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<AddPropertyCubit>().initKeyAccess();
      });
    }

    // Retrieve existing data if available
    if (state != null) {
      _selectedLocation = state.keyLocation;
      if (state.keyLocationCode != null) {
        _codeController.text = state.keyLocationCode!;
      }
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _codeFocusNode.removeListener(_updateKeyboardVisibility);
    _codeFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyKeysAccess,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  16.verticalSpace,

                  // Title: "Please tell us the key location"
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).addPropertyPleaseTellKey,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryColor,
                            textHeight: 32 / 24,
                          ),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).addPropertyKeyLocation,
                          style: AppTextStyleSU.semiBold24(
                            const Color(0xFF005CE6),
                            textHeight: 32 / 24,
                          ),
                        ),
                      ],
                    ),
                  ),

                  16.verticalSpace,

                  // Subtitle
                  Text(
                    AppLocalizations.of(
                      context,
                    ).addPropertyKeyAccessSubtitle,
                    style: AppTextStyleSU.regular16(
                      const Color(0xFF6A7282),
                      textHeight: 20 / 16,
                    ),
                  ),

                  16.verticalSpace,

                  // Keys location row
                  _buildKeysLocationRow(),

                  // Code row — only shown for Door Code / Lockbox
                  if (_showCodeField) ...[16.verticalSpace, _buildCodeRow()],

                  const Spacer(),

                  // Lockbox card
                  _buildLockboxCard(),

                      32.verticalSpace,
                    ],
                  ),
                ),
              ),

              // Bottom section (pinned)
              _buildBottomSection(),
            ],
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: [_codeFocusNode]),
            ),
        ],
      ),
    );
  }

  Widget _buildKeysLocationRow() {
    return Row(
      children: [
        // Key icon (solar:key-linear from SVG assets)
        SizedBox(
          width: 40.w,
          height: 40.h,
          child: Center(
            child: SvgPicture.asset(
              ImagePath.solarKeyLinear,
              width: 32.w,
              height: 32.h,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryColor,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
        12.horizontalSpace,
        // Label
        Text(
          AppLocalizations.of(context).addPropertyKeysLocationLabel,
          style: AppTextStyleSU.regular16(
            AppColors.primaryColor,
            textHeight: 26 / 16,
          ),
        ),
        const Spacer(),
        // Dropdown
        SizedBox(
          width: 180.w,
          height: 50.h,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedLocation,
                hint: Text(
                  AppLocalizations.of(context).addPropertySelectHint,
                  style: AppTextStyleSU.regular16(const Color(0xFF9AA2B0)),
                ),
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.primaryColor,
                  size: 24.r,
                ),
                isExpanded: true,
                style: AppTextStyleSU.regular16(AppColors.primaryColor),
                onChanged: (String? value) {
                  setState(() {
                    _selectedLocation = value;
                    context.read<AddPropertyCubit>().updateKeyAccessLocation(
                      value,
                    );
                    // Clear code when switching to non-code options
                    if (!_showCodeField) {
                      _codeController.clear();
                      context.read<AddPropertyCubit>().updateKeyLocationCode(
                        "",
                      );
                    }
                  });
                },
                items:
                    _locationOptions.map((String option) {
                      return DropdownMenuItem<String>(
                        value: option,
                        child: Text(option),
                      );
                    }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCodeRow() {
    return Row(
      children: [
        // Shield-key icon (hugeicons:shield-key)
        SizedBox(
          width: 40.w,
          height: 40.h,
          child: Center(
            child: SvgPicture.asset(
              ImagePath.solarGroup,
              width: 32.w,
              height: 32.h,
            ),
          ),
        ),
        12.horizontalSpace,
        // Label
        Text(
          AppLocalizations.of(context).addPropertyCodeLabel,
          style: AppTextStyleSU.regular16(
            AppColors.primaryColor,
            textHeight: 26 / 16,
          ),
        ),
        const Spacer(),
        // Text input
        SizedBox(
          width: 180.w,
          height: 50.h,
          child: TextField(
            controller: _codeController,
            focusNode: _codeFocusNode,
            textInputAction: TextInputAction.done,
            onChanged: (value) {
              setState(() {});
              context.read<AddPropertyCubit>().updateKeyLocationCode(value);
            },
            style: AppTextStyleSU.regular16(AppColors.primaryColor),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).addPropertyEnterCode,
              hintStyle: AppTextStyleSU.regular16(const Color(0xFF9AA2B0)),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 14.h,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(
                  color: Color(0xFFF3F4F6),
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: AppColors.primaryColor,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLockboxCard() {
    return Container(
      width: double.infinity,
      height: 168.h,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              AppLocalizations.of(context).addPropertyNoLockbox,
              style: AppTextStyleSU.semiBold20(
                AppColors.primaryColor,
                textHeight: 18 / 18,
              ),
            ),
            12.verticalSpace,
            Expanded(
              child: Row(
                children: [
                  // Lockbox image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.asset(
                      ImagePath.lockbox,
                      height: 108.h,
                      width: 108.w,
                      fit: BoxFit.cover,
                    ),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(
                            context,
                          ).addPropertyLockboxOrderInfo,
                          style: AppTextStyleSU.medium16(
                            AppColors.primaryColor,
                          ).copyWith(height: 1.3),
                        ),
                        const Spacer(),
                        // Order Now - outlined button
                        GestureDetector(
                          onTap: () {
                            // TODO: Handle order now
                          },
                          child: Container(
                            width: double.infinity,
                            height: 38.h,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: AppColors.primaryColor,
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).addPropertyOrderNow,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                  textHeight: 15 / 15,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
          // Next Button
          AppCommonButtonContainer(
            text: widget.isEditMode
                ? AppLocalizations.of(context).save
                : AppLocalizations.of(context).next,
            height: 50.h,
            onPressed: () {
              if (_isNextEnabled) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) =>
                            KeysProvidedPage(isEditMode: widget.isEditMode),
                  ),
                );
              }
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor:
                _isNextEnabled
                    ? AppColors.primaryColor
                    : const Color(0xFFE5E7EB),
            textColor: _isNextEnabled ? Colors.white : const Color(0xFF9AA2B0),
          ),
          if (!widget.isEditMode) ...[
            12.verticalSpace,
            _buildProgressBar(),
            16.verticalSpace,
          ],
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // 5 segments, all 5 active
    return Row(
      children: List.generate(5, (index) {
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 4 ? 5.w : 0),
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
