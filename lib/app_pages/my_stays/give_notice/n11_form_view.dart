import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/add_property/pages/signature/signature_page.dart';
import 'package:revun/app_pages/my_investments/offers/offer_action_dialogs/offer_action_bottom_sheet.dart';
import 'package:revun/app_pages/my_investments/offers/offer_action_dialogs/offer_decline_confirmation_dialog.dart';
import 'package:revun/app_pages/my_stays/current_stay_view.dart';
import 'package:revun/app_pages/my_stays/give_notice/counter_notice_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class N11FormView extends StatelessWidget {
  final String currentTerminationDate;
  final String newTerminationDate;

  const N11FormView({
    super.key,
    this.currentTerminationDate = 'August 15, 2026',
    this.newTerminationDate = 'September 31, 2026',
  });

  static Route route({
    String currentTerminationDate = 'August 15, 2026',
    String newTerminationDate = 'September 31, 2026',
  }) {
    return MaterialPageRoute(
      builder:
          (_) => N11FormView(
            currentTerminationDate: currentTerminationDate,
            newTerminationDate: newTerminationDate,
          ),
      settings: const RouteSettings(name: '/n11_form_view'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).n11FormTitle),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 130.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).n11CounterNoticeOverview,
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                ),
                16.verticalSpace,
                _buildOverviewCard(context),
                32.verticalSpace,
                Text(
                  AppLocalizations.of(context).n11DocumentPreview,
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                ),
                16.verticalSpace,
                _buildPdfPreview(),
                32.verticalSpace,
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomBar(context),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).n11NewTerminationDate,
                  style: AppTextStyleSU.regular18(AppColors.subTextColor),
                ),
              ),
              Text(
                newTerminationDate,
                style: AppTextStyleSU.regular16(AppColors.newPrimaryColor),
              ),
            ],
          ),
          16.verticalSpace,
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context).n11YourLeaseTerminationDate,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor),
                ),
                8.horizontalSpace,
                Text(
                  currentTerminationDate,
                  style: AppTextStyleSU.semiBold14(AppColors.subTextColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  DateTime _parseTerminationDate(String raw) {
    for (final pattern in const ['MMMM d, yyyy', 'MMM d, yyyy']) {
      try {
        return DateFormat(pattern).parseStrict(raw);
      } catch (_) {}
    }
    return DateTime.now().add(const Duration(days: 60));
  }

  void _popToCurrentStay(BuildContext context) {
    Navigator.popUntil(
      context,
      (route) => route.settings.name == CurrentStayView.name,
    );
  }

  void _onAccept(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SignatureScreen(
          submitText: AppLocalizations.of(context).n11Submit,
          showSteps: false,
          onSubmit: (_, __) => _popToCurrentStay(context),
        ),
      ),
    );
  }

  void _onCounter(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CounterNoticeView(
          ownerTerminationDate: _parseTerminationDate(newTerminationDate),
          onComplete: _popToCurrentStay,
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _N11Button(
              label: AppLocalizations.of(context).n11Decline,
              onTap: () {
                OfferActionBottomSheet.showSheet(
                  context,
                  title: AppLocalizations.of(context).n11DeclineOrCounterTitle,
                  subtitle:
                      AppLocalizations.of(context).n11DeclineOrCounterSubtitle,
                  declineTitle: AppLocalizations.of(context).n11DeclineNotice,
                  declineSubtitle:
                      AppLocalizations.of(context).n11DeclineNoticeSubtitle,
                  counterTitle: AppLocalizations.of(context).n11CounterNotice,
                  counterSubtitle:
                      AppLocalizations.of(context).n11CounterNoticeSubtitle,
                  declineTitleColor: AppColors.errorTextColor,
                  onDecline: () async {
                    var result = await OfferDeclineConfirmationDialog.show(
                      context,
                      declineOfferFrom: DeclineOfferFrom.owner,
                      title: AppLocalizations.of(context).n11DeclineNotice,
                      description:
                          AppLocalizations.of(context)
                              .n11DeclineNoticeDescription,
                      positiveBtn: AppLocalizations.of(context).n11DeclineNotice,
                    );
                    if (result) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => CurrentStayView(
                                Offer(
                                  id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                                  createdAt: DateTime.parse(
                                    "2026-01-16T13:06:41.298Z",
                                  ),
                                  moveInDate: DateTime.parse(
                                    "2026-01-16T13:06:41.298Z",
                                  ),
                                  expiresIn: "",
                                  status:
                                      OfferStatus.declined.getFormattedStatus(),
                                  agentId:
                                      "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                                  propertyId:
                                      "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                                  offerAmount: 1650,
                                  property: Property(
                                    id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                                    name:
                                        "422 Cherry Street, Toronto, ON M5A 4T3",
                                    address: "422 Cherry Street, Toronto, ON M5A 4T3",
                                    latitude: "43.6494",
                                    longitude: "-79.3551",
                                    thumbnailImage:
                                        "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
                                    city: "Toronto",
                                    isTaskScheduled: false,
                                  ),
                                ),
                              ),
                        ),
                        (route) => route.settings.name == CurrentStayView.name,
                      );
                    }
                  },
                  onCounter: () => _onCounter(context),
                );
              },
              filled: false,
            ),
            _N11Button(
              label: AppLocalizations.of(context).n11Accept,
              onTap: () => _onAccept(context),
              filled: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPdfPreview() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        height: 600.h,
        child: SfPdfViewer.asset(
          'assets/legal/form_410.pdf',
          canShowScrollHead: false,
          canShowScrollStatus: false,
          canShowPaginationDialog: false,
        ),
      ),
    );
  }
}

class _N11Button extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool filled;

  const _N11Button({
    required this.label,
    required this.onTap,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 50.h,
        width: 173.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? AppColors.newPrimaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Text(
          label,
          style: AppTextStyleSU.semiBold18(
            filled ? Colors.white : AppColors.newPrimaryColor,
          ),
        ),
      ),
    );
  }
}
