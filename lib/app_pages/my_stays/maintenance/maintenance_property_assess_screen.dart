import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

import 'maintenance_schedule_review_screen.dart';

class MaintenancePropertyAssessScreen extends StatefulWidget {
  final String? maintenanceRequestId;
  final String? tenantId;
  final String? propertyId;
  final String? ownerId;
  final String? buildingId;

  const MaintenancePropertyAssessScreen({
    super.key,
    this.maintenanceRequestId,
    this.tenantId,
    this.propertyId,
    this.ownerId,
    this.buildingId,
  });

  @override
  State<MaintenancePropertyAssessScreen> createState() =>
      _MaintenancePropertyAssessScreenState();
}

class _MaintenancePropertyAssessScreenState
    extends State<MaintenancePropertyAssessScreen> {
  final ValueNotifier<String?> _presence = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _keyLocation = ValueNotifier<String?>(null);
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _codeFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    _codeFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final hasFocus = _codeFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _presence.dispose();
    _keyLocation.dispose();
    _codeController.dispose();
    _codeFocusNode.removeListener(_onFocusChanged);
    _codeFocusNode.dispose();
    super.dispose();
  }

  void _onNext() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MaintenanceScheduleReviewScreen(
          maintenanceRequestId: widget.maintenanceRequestId,
          tenantId: widget.tenantId,
          propertyId: widget.propertyId,
          ownerId: widget.ownerId,
          buildingId: widget.buildingId,
          isPresent: _presence.value == 'Yes' ? 'YES' : 'NO',
          keyLocation: _keyLocation.value,
          lockBoxCode: _codeController.text,
        ),
      ),
    );
    if (result == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).maintenanceAssessTitle,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            _buildTitle(context),
            24.verticalSpace,
            _buildPresenceDropdown(),
            _buildKeyLocationSection(),
          ],
        ),
      ),
      bottomNavigationBar:
          _isKeyboardVisible
              ? KeyboardToolbar(focusNodes: [_codeFocusNode])
              : _buildBottomCta(),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: AppLocalizations.of(context).maintenanceAssessQuestionPrefix,
        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
        children: [
          TextSpan(
            text: AppLocalizations.of(context).maintenanceAssessQuestionHighlight,
            style: AppTextStyleSU.semiBold24(const Color(0xFF176FEB)),
          ),
          TextSpan(
            text: AppLocalizations.of(context).maintenanceAssessQuestionSuffix,
            style: AppTextStyleSU.semiBold24(AppColors.primaryText),
          ),
        ],
      ),
    );
  }

  Widget _buildPresenceDropdown() {
    return ValueListenableBuilder<String?>(
      valueListenable: _presence,
      builder: (context, value, _) {
        return Container(
          height: 50.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              hint: Text(
                AppLocalizations.of(context).maintenanceAssessSelect,
                style: AppTextStyleSU.regular16(AppColors.buttonDisabledColor),
              ),
              isExpanded: true,
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.subTextColor,
                size: 24.w,
              ),
              items: [
                DropdownMenuItem(
                  value: "Yes",
                  child: Text(AppLocalizations.of(context).yes),
                ),
                DropdownMenuItem(
                  value: "No",
                  child: Text(AppLocalizations.of(context).no),
                ),
              ],
              onChanged: (newValue) {
                _presence.value = newValue;
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildKeyLocationSection() {
    return ValueListenableBuilder<String?>(
      valueListenable: _presence,
      builder: (context, presenceValue, _) {
        if (presenceValue != "No") return const SizedBox.shrink();
        return ValueListenableBuilder<String?>(
          valueListenable: _keyLocation,
          builder: (context, keyLocValue, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                Text(
                  AppLocalizations.of(context).maintenanceAssessKeyLocationTitle,
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
                16.verticalSpace,
                Row(
                  children: [
                    SvgPicture.string(
                      '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M24.9072 23.4487C29.5606 23.4487 33.3339 19.6913 33.3339 15.0567C33.3339 10.422 29.5606 6.66602 24.9072 6.66602C20.2539 6.66602 16.4846 10.4233 16.4846 15.0567C16.4846 17.2033 17.4632 18.7647 17.4632 18.7647L7.2739 28.9113C6.81656 29.3673 6.17656 30.5513 7.2739 31.6447L8.4499 32.8153C8.90723 33.206 10.0566 33.7527 10.9966 32.8153L12.3699 31.45C13.7406 32.8153 15.3086 32.0353 15.8966 31.254C16.8752 29.8887 15.7006 28.522 15.7006 28.522L16.0926 28.1314C17.9726 30.006 19.6192 28.9127 20.2072 28.1314C21.1872 26.766 20.2072 25.3993 20.2072 25.3993C19.8152 24.6193 19.0312 24.6193 20.0112 23.6433L21.1872 22.4727C22.1272 23.2527 24.0606 23.4487 24.9099 23.4487H24.9072Z" stroke="#001D3D" stroke-width="1.6" stroke-linejoin="round"/>
<path d="M27.8461 15.0589C27.8443 15.8366 27.5338 16.5818 26.9827 17.1306C26.4316 17.6794 25.6852 17.9869 24.9074 17.9855C24.1297 17.9869 23.3832 17.6794 22.8321 17.1306C22.2811 16.5818 21.9705 15.8366 21.9688 15.0589C21.9694 14.6737 22.046 14.2924 22.1941 13.9367C22.3421 13.5811 22.5588 13.2581 22.8317 12.9862C23.1046 12.7144 23.4283 12.4989 23.7845 12.3521C24.1406 12.2053 24.5222 12.1302 24.9074 12.1309C25.2926 12.1302 25.6742 12.2053 26.0304 12.3521C26.3865 12.4989 26.7103 12.7144 26.9832 12.9862C27.256 13.2581 27.4727 13.5811 27.6208 13.9367C27.7688 14.2924 27.8454 14.6737 27.8461 15.0589Z" stroke="#001D3D" stroke-width="1.6"/>
</svg>
''',
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: Text(
                        AppLocalizations.of(
                          context,
                        ).maintenanceAssessKeyLocationLabel,
                        style: AppTextStyleSU.regular16(AppColors.primaryText),
                      ),
                    ),
                    SizedBox(
                      width: 180.w,
                      height: 50.h,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: AppColors.fieldBorderColor,
                            width: 1.5,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: keyLocValue,
                            hint: Text(
                              AppLocalizations.of(context).maintenanceAssessSelect,
                              style: AppTextStyleSU.regular14(
                                AppColors.subTextColor,
                              ),
                            ),
                            isExpanded: true,
                            icon: Icon(
                              Icons.keyboard_arrow_down,
                              color: AppColors.subTextColor,
                              size: 20.w,
                            ),
                            items: [
                              DropdownMenuItem(
                                value: "Lockbox",
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).maintenanceAssessKeyLockbox,
                                ),
                              ),
                              DropdownMenuItem(
                                value: "Door Code",
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).maintenanceAssessKeyDoorCode,
                                ),
                              ),
                              DropdownMenuItem(
                                value: "Front desk",
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).maintenanceAssessKeyFrontDesk,
                                ),
                              ),
                            ],
                            onChanged: (newValue) {
                              _keyLocation.value = newValue;
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (keyLocValue == "Lockbox" || keyLocValue == "Door Code") ...[
                  16.verticalSpace,
                  Row(
                    children: [
                      SvgPicture.string(
                        '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M28.9453 8.65935C26.4213 7.40468 23.3333 6.66602 19.9987 6.66602C16.6653 6.66602 13.5773 7.40468 11.0547 8.65935C9.81733 9.27535 9.19867 9.58335 8.6 10.5513C8.00133 11.5193 8 12.4553 8 14.33V18.9833C8 26.5607 14.056 30.7727 17.564 32.578C18.5427 33.0807 19.0307 33.3327 20 33.3327C20.9693 33.3327 21.4573 33.0807 22.436 32.578C25.9427 30.7727 32 26.5594 32 18.982V14.33C32 12.4553 32 11.5193 31.4 10.5513C30.8 9.58335 30.1827 9.27535 28.9453 8.65935Z" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M19.9987 18.6654C20.7059 18.6654 21.3842 18.3844 21.8843 17.8843C22.3844 17.3842 22.6654 16.7059 22.6654 15.9987C22.6654 15.2915 22.3844 14.6132 21.8843 14.1131C21.3842 13.613 20.7059 13.332 19.9987 13.332C19.2915 13.332 18.6132 13.613 18.1131 14.1131C17.613 14.6132 17.332 15.2915 17.332 15.9987C17.332 16.7059 17.613 17.3842 18.1131 17.8843C18.6132 18.3844 19.2915 18.6654 19.9987 18.6654ZM19.9987 18.6654V21.9987M19.9987 21.9987V23.9987C19.9987 24.3523 20.1392 24.6915 20.3892 24.9415C20.6393 25.1916 20.9784 25.332 21.332 25.332H22.6654M19.9987 21.9987H21.9987" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: ValueListenableBuilder(
                          valueListenable: _keyLocation,
                          builder: (context, value, child) {
                            return Text(
                              _keyLocation.value == "Lockbox"
                                  ? AppLocalizations.of(
                                    context,
                                  ).maintenanceAssessLockboxCode
                                  : AppLocalizations.of(
                                    context,
                                  ).maintenanceAssessDoorCode,
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(
                        width: 180.w,
                        height: 50.h,
                        child: TextField(
                          controller: _codeController,
                          focusNode: _codeFocusNode,
                          decoration: InputDecoration(
                            hintText:
                                AppLocalizations.of(
                                  context,
                                ).maintenanceAssessEnterCode,
                            hintStyle: AppTextStyleSU.regular14(
                              AppColors.subTextColor,
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 14.h,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(
                                color: AppColors.fieldBorderColor,
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(
                                color: AppColors.fieldBorderColor,
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(
                                color: AppColors.activeBorderColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildBottomCta() {
    return ValueListenableBuilder<String?>(
      valueListenable: _presence,
      builder: (context, value, _) {
        final bool isEnabled = value != null;
        return Padding(
          padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 42.h),
          child: SizedBox(
            width: double.infinity,
            height: 50.h,
            child: ElevatedButton(
              onPressed: isEnabled ? _onNext : null,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isEnabled
                        ? const Color(0xFF176FEB)
                        : AppColors.disableButtonColor,
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                disabledBackgroundColor: AppColors.disableButtonColor,
              ),
              child: Text(
                AppLocalizations.of(context).next,
                style: AppTextStyleSU.semiBold18(
                  isEnabled
                      ? AppColors.textWhiteColor
                      : AppColors.disableButtonTextColor,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
