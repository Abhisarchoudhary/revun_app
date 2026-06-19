import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/maintenance_service.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

import 'maintenance_upload_photos_screen.dart';

class MaintenanceIssueDetailsScreen extends StatefulWidget {
  final String? tenantId;
  final String? propertyId;
  final String? ownerId;
  final String? buildingId;

  const MaintenanceIssueDetailsScreen({
    super.key,
    this.tenantId,
    this.propertyId,
    this.ownerId,
    this.buildingId,
  });

  @override
  State<MaintenanceIssueDetailsScreen> createState() =>
      _MaintenanceIssueDetailsScreenState();
}

class _MaintenanceIssueDetailsScreenState
    extends State<MaintenanceIssueDetailsScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  final ValueNotifier<int> _charCount = ValueNotifier<int>(0);
  final ValueNotifier<bool> _isLoading = ValueNotifier<bool>(false);
  final FocusNode _descriptionFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    _descriptionController.addListener(() {
      _charCount.value = _descriptionController.text.length;
    });
    _descriptionFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final hasFocus = _descriptionFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _charCount.dispose();
    _isLoading.dispose();
    _descriptionFocusNode.removeListener(_onFocusChanged);
    _descriptionFocusNode.dispose();
    super.dispose();
  }

  /// Creates the maintenance request (`POST /maintenance/request`) with the
  /// entered description, then continues to the upload step carrying the new
  /// request id. Falls back to plain navigation when there are no IDs to scope
  /// the request (the upload step then creates it as before).
  Future<void> _onNext() async {
    if (_isLoading.value) return;

    String? maintenanceRequestId;
    final hasIds = widget.tenantId != null ||
        widget.propertyId != null ||
        widget.ownerId != null ||
        widget.buildingId != null;

    if (hasIds) {
      _isLoading.value = true;
      try {
        final response = await MaintenanceService.createRequest(
          description: _descriptionController.text,
          tenantId: widget.tenantId,
          propertyId: widget.propertyId,
          ownerId: widget.ownerId,
          buildingId: widget.buildingId,
        );
        maintenanceRequestId = response?['data']?['id']?.toString() ??
            response?['data']?['_id']?.toString();
      } finally {
        _isLoading.value = false;
      }
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MaintenanceUploadPhotosScreen(
          description: _descriptionController.text,
          maintenanceRequestId: maintenanceRequestId,
          tenantId: widget.tenantId,
          propertyId: widget.propertyId,
          ownerId: widget.ownerId,
          buildingId: widget.buildingId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).maintenanceIssueNewRequest,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: _buildTitle(context),
                  ),
                  24.verticalSpace,
                  _buildHeroImage(),
                  16.verticalSpace,
                  _buildDescriptionSection(context),
                  24.verticalSpace,
                ],
              ),
            ),
          ),
          if (_isKeyboardVisible)
            KeyboardToolbar(focusNodes: [_descriptionFocusNode])
          else
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 42.h),
              child: ValueListenableBuilder<int>(
                valueListenable: _charCount,
                builder: (context, count, _) {
                  return ValueListenableBuilder<bool>(
                    valueListenable: _isLoading,
                    builder: (context, loading, _) {
                      return AppCommonButton(
                        width: double.infinity,
                        text: AppLocalizations.of(context).next,
                        isDisabled: count == 0 || loading,
                        onPressed: _onNext,
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: AppLocalizations.of(context).maintenanceIssueTitlePrefix,
        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
        children: [
          TextSpan(
            text: AppLocalizations.of(context).maintenanceIssueTitleSuffix,
            style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImage() {
    return Image.asset(
      "assets/images/maintenance2.png",
      height: 200.h,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(height: 200.h, width: double.infinity);
      },
    );
  }

  Widget _buildDescriptionSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).maintenanceIssueDescriptionLabel,
            style: AppTextStyleSU.semiBold18(AppColors.primaryText),
          ),
          12.verticalSpace,
          Text(
            AppLocalizations.of(context).maintenanceIssueDescriptionHelper,
            style: AppTextStyleSU.semiBold16(
              const Color(0xFF6E7787),
              textHeight: 22 / 16,
            ),
          ),
          16.verticalSpace,
          Text(
            AppLocalizations.of(context).maintenanceIssueDescribePrompt,
            style: AppTextStyleSU.regular14(const Color(0xFF6E7787)),
          ),
          4.verticalSpace,
          Stack(
            children: [
              TextField(
                controller: _descriptionController,
                focusNode: _descriptionFocusNode,
                maxLines: 5,
                maxLength: 500,
                buildCounter:
                    (
                      context, {
                      required currentLength,
                      required isFocused,
                      maxLength,
                    }) => const SizedBox.shrink(),
                decoration: InputDecoration(
                  hintText:
                      AppLocalizations.of(context).maintenanceIssueDescriptionHint,
                  hintStyle: AppTextStyleSU.regular16(
                    const Color(0xFF9AA2B0),
                  ).copyWith(height: 1.3),
                  contentPadding: EdgeInsets.all(16.w),
                  constraints: BoxConstraints(minHeight: 120.h),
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
                      color: AppColors.blueSegment,
                      width: 1.5,
                    ),
                  ),
                ),
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
              Positioned(
                right: 4.w,
                bottom: 10.h,
                child: SvgPicture.string(
                  '''<svg width="12" height="12" viewBox="0 0 12 12" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M0.75 9.23535L9.23528 0.75007M4.99264 9.23535L9.23528 4.99271M8.17462 10.296L10.2959 8.17469" stroke="#6E7787" stroke-width="1.5" stroke-linecap="round"/>
</svg>''',
                  height: 12.h,
                  width: 12.w,
                ),
              ),
            ],
          ),
          4.verticalSpace,
          ValueListenableBuilder<int>(
            valueListenable: _charCount,
            builder: (context, count, _) {
              return Text(
                "$count/500 characters",
                style: AppTextStyleSU.regular14(AppColors.secondaryText),
              );
            },
          ),
        ],
      ),
    );
  }
}
