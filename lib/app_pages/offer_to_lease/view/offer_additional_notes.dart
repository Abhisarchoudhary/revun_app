import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

import 'offer_deadline.dart';

class OfferAdditionalNotes extends StatefulWidget {
  const OfferAdditionalNotes({super.key});

  @override
  State<OfferAdditionalNotes> createState() => _OfferAdditionalNotesState();
}

class _OfferAdditionalNotesState extends State<OfferAdditionalNotes> {
  TextEditingController notesController = TextEditingController();
  final FocusNode _notesFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    _notesFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final visible = _notesFocusNode.hasFocus;
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  @override
  void dispose() {
    _notesFocusNode.removeListener(_onFocusChanged);
    _notesFocusNode.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = notesController.text.isNotEmpty;

    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: AppLocalizations.of(context).offerToLeaseTitle,
        iconHeight: 40,
      ),
      bottomNavigationBar:
          _isKeyboardVisible
              ? KeyboardToolbar(focusNodes: [_notesFocusNode])
              : SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppCommonButtonContainer(
                          onPressed: () {
                            context.read<ReserveCubit>().setAdditionalNotes('');
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const OfferDeadline(),
                              ),
                            );
                          },
                          text:
                              AppLocalizations.of(
                                context,
                              ).offerToLeaseSkipAndContinue,
                          height: 50.h,
                          backgroundColor: Colors.transparent,
                          borderColor: Colors.transparent,
                          textColor:
                              hasValue
                                  ? AppColors.disableButtonColor
                                  : AppColors.newPrimaryColor,
                          fontStyle: AppTextStyleSU.regular18(
                            hasValue
                                ? AppColors.disableButtonColor
                                : AppColors.newPrimaryColor,
                          ),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                      16.horizontalSpace,
                      SizedBox(
                        width: 173.w,
                        child: AppCommonButtonContainer(
                          onPressed: () {
                            context
                                .read<ReserveCubit>()
                                .setAdditionalNotes(notesController.text);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const OfferDeadline(),
                              ),
                            );
                          },
                          text: AppLocalizations.of(context).offerToLeaseConfirm,
                          height: 50.h,
                          isDisabled: !hasValue,
                          borderRadius: BorderRadius.circular(16.r),
                          fontStyle: AppTextStyleSU.semiBold18(
                            hasValue
                                ? Colors.white
                                : AppColors.disableButtonTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: RichText(
                text: TextSpan(
                  text: AppLocalizations.of(context).offerToLeaseAdditionalPrefix,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text:
                          AppLocalizations.of(
                            context,
                          ).offerToLeaseNotesHighlight,
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Image.asset(
              "assets/images/additional_notes.png",
              height: 280.h,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 0),
              child: Text(
                AppLocalizations.of(context).offerToLeaseRequests,
                style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
              child: Container(
                height: 126.h,
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: AppColors.fieldBorderColor,
                    width: 1.5,
                  ),
                ),
                child: TextField(
                  controller: notesController,
                  focusNode: _notesFocusNode,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryText,
                    textHeight: 20 / 16,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText:
                        AppLocalizations.of(
                          context,
                        ).offerToLeaseRequestsHint,
                    hintStyle: AppTextStyleSU.regular16(
                      AppColors.activeBorderColor,
                      textHeight: 20 / 16,
                    ),
                    hintMaxLines: 5,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
