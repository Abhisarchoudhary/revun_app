import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:revun/app_pages/my_stays/give_notice/notice_terms_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/common_dropdown.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class MoveOutReasonView extends StatefulWidget {
  final NoticeType noticeType;
  final DateTime terminationDate;
  final Offer offer;

  const MoveOutReasonView({
    super.key,
    required this.noticeType,
    required this.terminationDate,
    required this.offer,
  });

  @override
  State<MoveOutReasonView> createState() => _MoveOutReasonViewState();
}

class _MoveOutReasonViewState extends State<MoveOutReasonView> {
  String? _selectedReason;
  final TextEditingController _otherController = TextEditingController();
  final FocusNode _otherFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  static const List<String> _reasons = [
    "Job relocation",
    "Buying a home",
    "Rent too high",
    "Personal reasons",
    "Other",
  ];

  bool get _isNextDisabled {
    if (_selectedReason == null) return true;
    if (_selectedReason == "Other" && _otherController.text.trim().isEmpty) {
      return true;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _otherController.addListener(() {
      setState(() {});
    });
    _otherFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final hasFocus = _otherFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _otherController.dispose();
    _otherFocusNode.removeListener(_onFocusChanged);
    _otherFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).moveOutReasonGiveNotice),
      bottomNavigationBar: _isKeyboardVisible
          ? KeyboardToolbar(focusNodes: [_otherFocusNode])
          : SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                child: AppCommonButton(
                  text: AppLocalizations.of(context).next,
                  isDisabled: _isNextDisabled,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => NoticeTermsView(
                              noticeType: widget.noticeType,
                              terminationDate: widget.terminationDate,
                              offer: widget.offer,
                              reasonForLeaving: _selectedReason!,
                              writeReason: _otherController.text.trim(),
                            ),
                      ),
                    );
                  },
                ),
              ),
            ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              8.verticalSpace,
              RichText(
                text: TextSpan(
                  text: AppLocalizations.of(context).moveOutReasonReasonFor,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).moveOutReasonMovingOut,
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,
              Text(
                AppLocalizations.of(context).moveOutReasonImproveExperience,
                style: AppTextStyleSU.regular16(
                  AppColors.subTextColor,
                ).copyWith(letterSpacing: 0.32),
              ),
              8.verticalSpace,
              CommonDropdown(
                options: _reasons,
                selectedValue: _selectedReason,
                hintText: AppLocalizations.of(context).moveOutReasonSelectHint,
                height: 50.h,
                spacer: true,
                mainAxisAlignment: MainAxisAlignment.start,
                onChanged: (value) {
                  setState(() {
                    _selectedReason = value;
                    if (value != "Other") {
                      _otherController.clear();
                    }
                  });
                },
              ),
              if (_selectedReason == "Other") ...[
                24.verticalSpace,
                Text(
                  AppLocalizations.of(context).moveOutReasonWriteReason,
                  style: AppTextStyleSU.regular16(
                    AppColors.subTextColor,
                  ).copyWith(letterSpacing: 0.32),
                ),
                8.verticalSpace,
                TextField(
                  controller: _otherController,
                  focusNode: _otherFocusNode,
                  maxLines: 1,
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context).moveOutReasonWriteHere,
                    hintStyle: AppTextStyleSU.regular16(AppColors.subTextColor),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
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
                        color: AppColors.newPrimaryColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
