import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/tour_and_task_services.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/agent_report_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class ReportUserView extends StatefulWidget {
  final String userName;
  final String? agentId;

  const ReportUserView({super.key, this.userName = 'Andres H', this.agentId});

  @override
  State<ReportUserView> createState() => _ReportUserViewState();
}

class _ReportUserViewState extends State<ReportUserView> {
  static const List<_ReportReason> _reasons = [
    _ReportReason('Scam or fraud'),
    _ReportReason('Abusive and disrespectful'),
    _ReportReason('Nudity or sexual activity'),
    _ReportReason('Hate speech'),
    _ReportReason('Violence or graphic content'),
    _ReportReason('Selling illegal goods'),
    _ReportReason('Pretending to be someone else'),
    _ReportReason('Suicide, self-injury'),
    _ReportReason('Spam'),
    _ReportReason(
      'Something else',
      subtitle: 'You need to provide more information for this option.',
      requiresDetails: true,
    ),
  ];

  int? _selectedIndex;
  bool _blockUser = false;
  final TextEditingController _detailsController = TextEditingController();
  final FocusNode _detailsFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    _detailsController.addListener(_onDetailsChanged);
    _detailsFocusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _detailsController.removeListener(_onDetailsChanged);
    _detailsController.dispose();
    _detailsFocusNode.removeListener(_onFocusChanged);
    _detailsFocusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    final visible = _detailsFocusNode.hasFocus;
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  void _onDetailsChanged() {
    if (_selectedIndex != null && _reasons[_selectedIndex!].requiresDetails) {
      setState(() {});
    }
  }

  bool get _canSubmit {
    if (_selectedIndex == null) return false;
    final reason = _reasons[_selectedIndex!];
    if (reason.requiresDetails && _detailsController.text.trim().isEmpty) {
      return false;
    }
    return true;
  }

  void _onSelectReason(int index) {
    setState(() {
      _selectedIndex = index;
      _detailsController.clear();
    });
  }

  Future<void> _onSubmit() async {
    final reason = _reasons[_selectedIndex!].label;
    final details = _detailsController.text.trim();

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => const AppLoader(),
    );

    final success = await TourAndTaskServices.submitAgentReport(
      AgentReportModel(
        agentId: widget.agentId ?? '',
        tourId: null,
        type: "AGENT",
        reason: reason,
        description: details.isEmpty ? null : details,
      ),
    );

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    if (success) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).reportUserReportedSuccessfully,
        type: ToastType.success,
      );
    }
    Navigator.of(context).pop(_blockUser);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).reportUserTitle),
      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [_buildTitleSection(), _buildReasonList()],
                    ),
                  ),
                ),
                _buildBlockCheckbox(),
                _buildCta(),
              ],
            ),
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: [_detailsFocusNode]),
            ),
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Report ${widget.userName}',
            style: AppTextStyleSU.semiBold20(
              AppColors.primaryText,
              textHeight: 1.2,
            ),
          ),
          16.verticalSpace,
          Text(
            AppLocalizations.of(context).reportUserConfidentialNotice,
            style: AppTextStyleSU.regular16(
              AppColors.textSecondary,
              textHeight: 1.4,
            ).copyWith(letterSpacing: 0.32),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(_reasons.length, (i) {
        final reason = _reasons[i];
        final isSelected = _selectedIndex == i;
        final isLast = i == _reasons.length - 1;
        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 8.h),
          child: _buildReasonItem(i, reason, isSelected),
        );
      }),
    );
  }

  Widget _buildReasonItem(int index, _ReportReason reason, bool isSelected) {
    return InkWell(
      onTap: () => _onSelectReason(index),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child:
                      reason.subtitle == null
                          ? Text(
                            reason.label,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                              textHeight: 1.2,
                            ).copyWith(letterSpacing: 0.32),
                          )
                          : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                reason.label,
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                  textHeight: 1.2,
                                ).copyWith(letterSpacing: 0.32),
                              ),
                              4.verticalSpace,
                              Text(
                                reason.subtitle!,
                                style: AppTextStyleSU.regular14(
                                  AppColors.textSecondary,
                                  textHeight: 1.3,
                                ).copyWith(letterSpacing: 0.384),
                              ),
                            ],
                          ),
                ),
                8.horizontalSpace,
                _buildRadio(isSelected),
              ],
            ),
            if (isSelected) ...[
              8.verticalSpace,
              _buildDetailsField(reason.requiresDetails),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRadio(bool selected) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primaryColor, width: 2),
      ),
      alignment: Alignment.center,
      child:
          selected
              ? Container(
                width: 12.w,
                height: 12.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryColor,
                ),
              )
              : null,
    );
  }

  Widget _buildDetailsField(bool required) {
    return Container(
      constraints: BoxConstraints(minHeight: 69.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.fieldBorderColor),
        borderRadius: BorderRadius.circular(8.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: TextField(
        controller: _detailsController,
        focusNode: _detailsFocusNode,
        maxLines: null,
        minLines: 1,
        cursorColor: AppColors.primaryColor,
        style: AppTextStyleSU.regular16(
          AppColors.primaryText,
          textHeight: 1.4,
        ).copyWith(letterSpacing: 0.32),
        decoration: InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText:
              required
                  ? AppLocalizations.of(context).reportUserTellUsWhatHappened
                  : AppLocalizations.of(context).reportUserAddMoreDetails,
          hintStyle: AppTextStyleSU.regular16(
            AppColors.buttonDisabledColor,
            textHeight: 1.4,
          ).copyWith(letterSpacing: 0.32),
        ),
      ),
    );
  }

  Widget _buildBlockCheckbox() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: InkWell(
        onTap: () => setState(() => _blockUser = !_blockUser),
        child: Row(
          children: [
            SizedBox(
              width: 24.w,
              height: 24.w,
              child: Center(child: _buildCheckbox(_blockUser)),
            ),
            12.horizontalSpace,
            Expanded(
              child: Text(
                AppLocalizations.of(context).reportUserBlockTheUser,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 1.4,
                ).copyWith(letterSpacing: 0.32),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckbox(bool checked) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        color: checked ? AppColors.primaryColor : Colors.transparent,
        border: Border.all(color: AppColors.primaryColor, width: 1.5),
        borderRadius: BorderRadius.circular(3.r),
      ),
      child:
          checked
              ? const Icon(Icons.check, color: Colors.white, size: 14)
              : null,
    );
  }

  Widget _buildCta() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
      child: SizedBox(
        width: 360.w,
        child: AppCommonButton(
          text: AppLocalizations.of(context).reportUserSubmitReport,
          height: 50.h,
          isDisabled: !_canSubmit,
          backgroundColor: AppColors.newPrimaryColor,
          borderColor: AppColors.newPrimaryColor,
          borderRadius: BorderRadius.circular(16.r),
          fontStyle: AppTextStyleSU.semiBold(
            Colors.white,
            18,
            textHeight: 1.15,
          ),
          onPressed: _onSubmit,
        ),
      ),
    );
  }
}

class _ReportReason {
  final String label;
  final String? subtitle;
  final bool requiresDetails;

  const _ReportReason(
    this.label, {
    this.subtitle,
    this.requiresDetails = false,
  });
}

class ReportUserArgs {
  final String userName;
  final String? agentId;

  const ReportUserArgs({required this.userName, this.agentId});
}
