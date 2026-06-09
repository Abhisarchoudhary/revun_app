import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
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
                      'Warning',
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
          _sectionHeader('Public Record Overview', showInfo: true),
          SizedBox(height: 16.h),
          _overviewRow('Public court records', isWarning: false),
          _overviewRow('Adverse media search', isWarning: true),
          _overviewRow('Fraud watchlist', isWarning: false),
          _overviewRow('Known affiliations', isWarning: false),
          _overviewRow('Global clearance check', isWarning: false),
          _overviewRow(
            'Openroom',
            hasInfo: true,
            isWarning: true,
            infoString:
                "Scans the Openroom database for crowdsourced court orders, monetary judgments, or eviction records uploaded by other landlords. A warning indicates a potential match found in their records.",
          ),
          _overviewRow(
            'CanLII',
            hasInfo: true,
            isWarning: true,
            infoString:
                "Checks the Canadian Legal Information Institute for publicly accessible decisions from provincial courts and administrative tribunals (like the LTB). This helps identify past legal disputes involving the applicant.",
          ),
          _overviewRow(
            'SOQUIJ / TAL',
            hasInfo: true,
            isWarning: true,
            infoString:
                "Searches Quebec-specific legal databases, including the Tribunal administratif du logement (TAL). It identifies previous rental board hearings, judgments, or filings within the province of Quebec.",
          ),
          _overviewRow('Public safety check', isWarning: false),
          _overviewRow('Other searches', isWarning: false, isLast: true),
          24.verticalSpace,

          // ── Local Inquiries ─────────────────────────────────────────────
          _sectionHeader('Local Inquiries', count: 4),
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
          _sectionHeader('Bankruptcies', count: 1),
          24.verticalSpace,
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                _cardHeaderRow('Trustee company', 'ECKERT Associates'),
                14.verticalSpace,
                _cardRow('Intent or disposition', 'Discharged'),
                _cardRow('Liability amount', '\$\$86,000'),
                _cardRow('Assets', '-'),
                _cardRow('Date filed', 'Feb 02, 2018'),
                _cardRow('Account type', 'Individual account'),
                _cardRow(
                  'Trustee \nname',
                  '*****00181 OFF SUP BKRPT',
                  isLast: true,
                ),
              ],
            ),
          ),

          40.verticalSpace,

          // ── Collections ─────────────────────────────────────────────────
          _sectionHeader('Collections', count: 1),
          24.verticalSpace,
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                _cardHeaderRow('Creditor name', 'Cash money'),
                _cardRow('Balance amount', '-'),
                _cardRow('Original amount', '-'),
                _cardRow('Collections agency', '-'),
                _cardRow('Narratives', '-'),
                _cardRow('Assigned date', 'Sept 01, 2020'),
                _cardRow('Date reported', '-'),
                _cardRow('Date paid', 'Sept 01, 2020'),
                _cardRow('Paid / Unpaid', 'Unpaid', isLast: true),
              ],
            ),
          ),

          40.verticalSpace,

          // ── Secured Loans ────────────────────────────────────────────────
          _sectionHeader('Secured Loans', count: 1),
          24.verticalSpace,
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                _cardHeaderRow('Creditor name', 'Bank of Montreal'),
                _cardRow('Original balance', '\$23,456'),
                _cardRow('Court entity', '-'),
                _cardRow('Narratives', '-'),
                _cardRow('Date filed', 'Sept 01, 2020'),
                _cardRow('Maturity date', '-'),
                _cardRow('Joint status', '-', isLast: true),
              ],
            ),
          ),

          40.verticalSpace,

          // ── Liens ────────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Liens',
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
                  'None found',
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.regular14(AppColors.textSecondary),
                ),
              ),
            ],
          ),

          44.verticalSpace,

          // ── Legal Items ──────────────────────────────────────────────────
          _sectionHeader('Legal Items', count: 1),
          SizedBox(height: 16.h),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              children: [
                _cardHeaderRow('Plaintiff', 'CIBC'),
                _cardRow('Court entity', '057VS45033 BC REGINA'),
                _cardRow('Case number', '12341234'),
                _cardRow('Amount', '\$75,618'),
                _cardRow('Date filed', 'Sept 01, 2020'),
                _cardRow('Date satisfied', '-'),
                _cardRow('Description', '-', isLast: true),
              ],
            ),
          ),

          44.verticalSpace,

          // ── Consumer Statements ──────────────────────────────────────────
          _sectionHeader('Consumer Statements', count: 1),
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
          _sectionHeader('Credit File Metadata', count: 1),
          SizedBox(height: 16.h),
          _inquiryRow('File open date', 'Sept 01, 1979'),
          _inquiryRow('Date of last activity', 'Sept 01, 2020'),
          _inquiryRow('Date of request', 'Sept 01, 2020'),
          _inquiryRow('Hit result', 'HIT'),
          _inquiryRow('Data warning messages', '-'),
          _inquiryRow('Alert indicators', '-', isLast: true),

          SizedBox(height: 32.h),
        ],
      ),
    );
  }
}
