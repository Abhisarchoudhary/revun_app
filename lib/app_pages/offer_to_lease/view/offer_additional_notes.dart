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

  // Lifts the notes field above the keyboard once it has animated in.
  final ScrollController _scrollController = ScrollController();

  // On the OUTER container of the field (not the TextField itself): a multiline
  // expanding TextField owns an internal Scrollable, so ensureVisible on the
  // focus node would scroll that instead of the page. Targeting the wrapper
  // resolves the page's SingleChildScrollView.
  final GlobalKey _fieldKey = GlobalKey();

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
    if (visible) _autoScrollOnFocus();
  }

  /// On focus, wait for the keyboard to animate in, then lift the field so it
  /// sits just above the keyboard (alignment near the bottom of the viewport).
  void _autoScrollOnFocus() {
    Future.delayed(const Duration(milliseconds: 250), () {
      if (!mounted || !_notesFocusNode.hasFocus) return;
      final ctx = _fieldKey.currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 1.0,
        alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _notesFocusNode.removeListener(_onFocusChanged);
    _notesFocusNode.dispose();
    _scrollController.dispose();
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
              ? KeyboardToolbar(
                focusNodes: [_notesFocusNode],
                inBottomNavigationBar: true,
                doneLabel: 'Next',
                doneEnabled: hasValue,
                onDone: () {
                  final reserveCubit = context.read<ReserveCubit>();
                  reserveCubit.setAdditionalNotes(notesController.text);
                  // Persist the notes via PUT /my-stays/reserves.
                  reserveCubit.submit();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OfferDeadline(),
                    ),
                  );
                },
              )
              : SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppCommonButtonContainer(
                          onPressed: () {
                            final reserveCubit = context.read<ReserveCubit>();
                            reserveCubit.setAdditionalNotes('');
                            // Persist the notes via PUT /my-stays/reserves.
                            reserveCubit.submit();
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
                            final reserveCubit = context.read<ReserveCubit>();
                            reserveCubit.setAdditionalNotes(notesController.text);
                            // Persist the notes via PUT /my-stays/reserves.
                            reserveCubit.submit();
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
        controller: _scrollController,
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
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              height: _isKeyboardVisible ? 140.h : 280.h,
              width: double.infinity,
              child: Image.asset(
                "assets/images/additional_notes.png",
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 0),
              child: Text(
                AppLocalizations.of(context).offerToLeaseRequests,
                style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              ),
            ),
            Padding(
              key: _fieldKey,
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
