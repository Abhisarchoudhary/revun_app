import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:super_tooltip/super_tooltip.dart';

// ---------------------------------------------------------------------------
// Public Record Tab
// ---------------------------------------------------------------------------

class PublicRecordTab extends StatelessWidget {
  const PublicRecordTab({super.key});

  Widget _sectionHeader(String title, {bool showInfo = false, int? count}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(
              title,
              style: AppTextStyleSU.semiBold20(AppColors.primaryText),
            ),
            if (showInfo) ...[
              12.horizontalSpace,
              Icon(
                Icons.info_outline,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ],
          ],
        ),
        if (count != null)
          Text(
            count.toString(),
            style: AppTextStyleSU.regular16(AppColors.textSecondary),
          ),
      ],
    );
  }

  Widget _overviewRow(
    BuildContext context,
    String label, {
    bool hasInfo = false,
    String? infoString,
    required bool isWarning,
    bool isLast = false,
  }) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    label,
                    style: AppTextStyleSU.regular16(AppColors.textSecondary),
                  ),
                  if (hasInfo) ...[
                    8.horizontalSpace,
                    SuperTooltip(
                      interactionConfig: InteractionConfiguration(
                        hideOnBarrierTap: true,
                        hideOnTap: true,
                      ),
                      barrierConfig: BarrierConfiguration(
                        show: true,
                        color: Colors.transparent,
                      ),
                      constraints: BoxConstraints(maxWidth: 252.w),
                      style: TooltipStyle(
                        backgroundColor: Color(0xFF333333),
                        borderRadius: 8,
                      ),
                      content: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          infoString ?? "",
                          style: AppTextStyleSU.regular14(
                            Colors.white,
                          ).copyWith(height: 1.3),
                        ),
                      ),
                      child: Icon(
                        Icons.info_outline,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
              if (isWarning)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.darkYellowColor,
                      size: 16,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      AppLocalizations.of(context).creditReportWarning,
                      style: AppTextStyleSU.semiBold14(
                        AppColors.darkYellowColor,
                      ),
                    ),
                  ],
                )
              else
                SvgPicture.asset(
                  'assets/svg_icons/Revun Tenant Icon.svg',
                  width: 30,
                  height: 30,
                ),
            ],
          ),
        ),
        // if (!isLast) Container(height: 1, color: const Color(0xFFE5E7EB)),
      ],
    );
  }

  Widget _inquiryRow(String date, String name, {bool isLast = false}) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: AppTextStyleSU.regular16(AppColors.textSecondary),
              ),
              Text(
                name,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 20 / 16,
                ),
              ),
            ],
          ),
        ),
        // if (!isLast) Container(height: 1, color: const Color(0xFFE5E7EB)),
      ],
    );
  }

  Widget _cardHeaderRow(String leftLabel, String rightValue) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8.r),
          topRight: Radius.circular(8.r),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            leftLabel,
            style: AppTextStyleSU.semiBold16(AppColors.textSecondary),
          ),
          Text(
            rightValue,
            style: AppTextStyleSU.semiBold16(AppColors.primaryText),
          ),
        ],
      ),
    );
  }

  Widget _cardRow(String label, String value, {bool isLast = false}) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppTextStyleSU.regular16(AppColors.textSecondary),
              ),
              Text(
                value,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 20 / 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Public Record Overview ──────────────────────────────────────
          _sectionHeader(
            AppLocalizations.of(context).creditReportPublicRecordOverview,
            showInfo: true,
          ),
          SizedBox(height: 16.h),
          _overviewRow(
            context,
            AppLocalizations.of(context).creditReportPublicCourtRecords,
            isWarning: false,
          ),
          _overviewRow(
            context,
            AppLocalizations.of(context).creditReportAdverseMediaSearch,
            isWarning: true,
          ),
          _overviewRow(
            context,
            AppLocalizations.of(context).creditReportFraudWatchlist,
            isWarning: false,
          ),
          _overviewRow(
            context,
            AppLocalizations.of(context).creditReportKnownAffiliations,
            isWarning: false,
          ),
          _overviewRow(
            context,
            AppLocalizations.of(context).creditReportGlobalClearanceCheck,
            isWarning: false,
          ),
          _overviewRow(
            context,
            'Openroom',
            hasInfo: true,
            isWarning: true,
            infoString: AppLocalizations.of(context).creditReportOpenroomInfo,
          ),
          _overviewRow(
            context,
            'CanLII',
            hasInfo: true,
            isWarning: true,
            infoString: AppLocalizations.of(context).creditReportCanLIIInfo,
          ),
          _overviewRow(
            context,
            'SOQUIJ / TAL',
            hasInfo: true,
            isWarning: true,
            infoString: AppLocalizations.of(context).creditReportSoquijTalInfo,
          ),
          _overviewRow(
            context,
            AppLocalizations.of(context).creditReportPublicSafetyCheck,
            isWarning: false,
          ),
          _overviewRow(
            context,
            AppLocalizations.of(context).creditReportOtherSearches,
            isWarning: false,
            isLast: true,
          ),
          24.verticalSpace,

          // ── Local Inquiries ─────────────────────────────────────────────
          _sectionHeader(
            AppLocalizations.of(context).creditReportLocalInquiries,
            count: 4,
          ),
          24.verticalSpace,
          _inquiryRow('Jun 21, 2020', 'TDCT Bank'),
          _inquiryRow('Sept 05, 2019', 'CAPONE Bank'),
          _inquiryRow('May 28, 2019', 'IA Auto Finance Inc'),
          _inquiryRow(
            'Nov 04, 2017',
            'Northbattleford\n           Hyundai',
            isLast: true,
          ),

          24.verticalSpace,

          // ── Bankruptcies ────────────────────────────────────────────────
          _sectionHeader(
            AppLocalizations.of(context).creditReportBankruptcies,
            count: 1,
          ),
          24.verticalSpace,
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                _cardHeaderRow(
                  AppLocalizations.of(context).creditReportTrusteeCompany,
                  'ECKERT Associates',
                ),
                14.verticalSpace,
                _cardRow(
                  AppLocalizations.of(context).creditReportIntentOrDisposition,
                  'Discharged',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportLiabilityAmount,
                  '\$\$86,000',
                ),
                _cardRow(AppLocalizations.of(context).creditReportAssets, '-'),
                _cardRow(
                  AppLocalizations.of(context).creditReportDateFiled,
                  'Feb 02, 2018',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportAccountType,
                  'Individual account',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportTrusteeName,
                  '*****00181 OFF SUP BKRPT',
                  isLast: true,
                ),
              ],
            ),
          ),

          40.verticalSpace,

          // ── Collections ─────────────────────────────────────────────────
          _sectionHeader(
            AppLocalizations.of(context).creditReportCollections,
            count: 1,
          ),
          24.verticalSpace,
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                _cardHeaderRow(
                  AppLocalizations.of(context).creditReportCreditorName,
                  'Cash money',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportBalanceAmount,
                  '-',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportOriginalAmount,
                  '-',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportCollectionsAgency,
                  '-',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportNarratives,
                  '-',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportAssignedDate,
                  'Sept 01, 2020',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportDateReported,
                  '-',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportDatePaid,
                  'Sept 01, 2020',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportPaidUnpaid,
                  'Unpaid',
                  isLast: true,
                ),
              ],
            ),
          ),

          40.verticalSpace,

          // ── Secured Loans ────────────────────────────────────────────────
          _sectionHeader(
            AppLocalizations.of(context).creditReportSecuredLoans,
            count: 1,
          ),
          24.verticalSpace,
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                _cardHeaderRow(
                  AppLocalizations.of(context).creditReportCreditorName,
                  'Bank of Montreal',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportOriginalBalance,
                  '\$23,456',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportCourtEntity,
                  '-',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportNarratives,
                  '-',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportDateFiled,
                  'Sept 01, 2020',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportMaturityDate,
                  '-',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportJointStatus,
                  '-',
                  isLast: true,
                ),
              ],
            ),
          ),

          40.verticalSpace,

          // ── Liens ────────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).creditReportLiens,
                style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              ),
              Container(
                height: 27.h,
                width: 92.w,
                alignment: Alignment.center,
                // 👈 ADD THIS
                decoration: BoxDecoration(
                  color: AppColors.selectedBGColor,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  AppLocalizations.of(context).creditReportNoneFound,
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.regular14(AppColors.textSecondary),
                ),
              ),
            ],
          ),

          44.verticalSpace,

          // ── Legal Items ──────────────────────────────────────────────────
          _sectionHeader(
            AppLocalizations.of(context).creditReportLegalItems,
            count: 1,
          ),
          SizedBox(height: 16.h),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                _cardHeaderRow(
                  AppLocalizations.of(context).creditReportPlaintiff,
                  'CIBC',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportCourtEntity,
                  '057VS45033 BC REGINA',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportCaseNumber,
                  '12341234',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportAmount,
                  '\$75,618',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportDateFiled,
                  'Sept 01, 2020',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportDateSatisfied,
                  '-',
                ),
                _cardRow(
                  AppLocalizations.of(context).creditReportDescription,
                  '-',
                  isLast: true,
                ),
              ],
            ),
          ),

          44.verticalSpace,

          // ── Consumer Statements ──────────────────────────────────────────
          _sectionHeader(
            AppLocalizations.of(context).creditReportConsumerStatements,
            count: 1,
          ),
          24.verticalSpace,
          Text(
            'Jan 12, 2021',
            style: AppTextStyleSU.semiBold16(AppColors.textSecondary),
          ),
          SizedBox(height: 16.h),
          Text(
            '**** WARNING ****\nALERT TO VERIFY CONSUMER\'S IDENTITY - PLEASE CONTACT CONSUMER AT\n(404)-874-3753 BEFORE EXTENDING \nCREDIT',
            style: AppTextStyleSU.regular16(
              AppColors.primaryText,
              textHeight: 20 / 16,
            ).copyWith(letterSpacing: 0.2),
          ),

          40.verticalSpace,

          // ── Credit File Metadata ─────────────────────────────────────────
          _sectionHeader(
            AppLocalizations.of(context).creditReportCreditFileMetadata,
            count: 1,
          ),
          SizedBox(height: 16.h),
          _inquiryRow(
            AppLocalizations.of(context).creditReportFileOpenDate,
            'Sept 01, 1979',
          ),
          _inquiryRow(
            AppLocalizations.of(context).creditReportDateOfLastActivity,
            'Sept 01, 2020',
          ),
          _inquiryRow(
            AppLocalizations.of(context).creditReportDateOfRequest,
            'Sept 01, 2020',
          ),
          _inquiryRow(
            AppLocalizations.of(context).creditReportHitResult,
            'HIT',
          ),
          _inquiryRow(
            AppLocalizations.of(context).creditReportDataWarningMessages,
            '-',
          ),
          _inquiryRow(
            AppLocalizations.of(context).creditReportAlertIndicators,
            '-',
            isLast: true,
          ),

          SizedBox(height: 32.h),
        ],
      ),
    );
  }
}
