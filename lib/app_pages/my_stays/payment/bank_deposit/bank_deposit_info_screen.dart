import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:photo_view/photo_view.dart';
import 'package:revun/app_pages/my_stays/payment/bank_deposit/bank_deposit_details_screen.dart';
import 'package:revun/app_pages/my_stays/payment/bank_deposit/bank_deposit_payload.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class BankDepositInfoScreen extends StatefulWidget {
  final double payableAmount;
  final String? appBarTitle;

  const BankDepositInfoScreen({
    super.key,
    required this.payableAmount,
    this.appBarTitle,
  });

  @override
  State<BankDepositInfoScreen> createState() => _BankDepositInfoScreenState();
}

class _BankDepositInfoScreenState extends State<BankDepositInfoScreen> {
  bool _expanded = false;

  static const String _sampleReceiptAsset = 'assets/images/receipt.png';

  void _showFullscreen() {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              PhotoView(
                imageProvider: const AssetImage(_sampleReceiptAsset),
                backgroundDecoration: const BoxDecoration(color: Colors.black),
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 3,
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 8.h,
                right: 8.w,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: 24.w),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: widget.appBarTitle ?? AppLocalizations.of(context).bankDepositTitle,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _samplePreview(),
                  24.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ).copyWith(height: 24 / 16),
                            children: [
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).bankDepositInstructionPart1,
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).bankDepositInstructionThirdParty,
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ).copyWith(height: 24 / 16),
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).bankDepositInstructionPart2,
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).bankDepositInstructionBelowOnThis,
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ).copyWith(height: 24 / 16),
                              ),
                              if (!_expanded) const TextSpan(text: '...'),
                            ],
                          ),
                        ),
                        if (_expanded) ...[
                          12.verticalSpace,
                          Text(
                            AppLocalizations.of(
                              context,
                            ).bankDepositInstructionExpanded,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ).copyWith(height: 24 / 16),
                          ),
                        ],
                        12.verticalSpace,
                        Center(
                          child: InkWell(
                            onTap: () => setState(() => _expanded = !_expanded),
                            child: Text(
                              _expanded
                                  ? AppLocalizations.of(context).bankDepositReadLess
                                  : AppLocalizations.of(context).bankDepositReadMore,
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                              ).copyWith(decoration: TextDecoration.underline),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  32.verticalSpace,
                  Text(
                    AppLocalizations.of(context).bankDepositDepositDetails,
                    style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  _detailRow(
                    AppLocalizations.of(context).bankDepositBankName,
                    'The Bank of Nova Scotia',
                  ),
                  _detailRow(
                    AppLocalizations.of(context).bankDepositTransitNumber,
                    '74062',
                  ),
                  _detailRow(
                    AppLocalizations.of(context).bankDepositAccountNumber,
                    '0020516',
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            child: AppCommonButton(
              width: double.infinity,
              text: AppLocalizations.of(context).continueButton,
              onPressed: () async {
                final payload = await Navigator.of(
                  context,
                ).push<BankDepositPayload>(
                  MaterialPageRoute(
                    settings: const RouteSettings(name: 'bank_deposit_flow'),
                    builder:
                        (_) => BankDepositDetailsScreen(
                          payableAmount: widget.payableAmount,
                        ),
                  ),
                );
                if (!mounted) return;
                Navigator.of(context).pop(payload);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _samplePreview() {
    return GestureDetector(
      onTap: _showFullscreen,
      child: Container(
        height: 200.h,
        decoration: BoxDecoration(
          color: const Color(0xFFF9F9F9),
          border: Border.all(color: const Color(0xFF9AA2B0), width: 1),
          borderRadius: BorderRadius.circular(16.r),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: 68.w,
              top: -12.h,
              width: 252.w,
              height: 375.h,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.r),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 4,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: Image.asset(
                    _sampleReceiptAsset,
                    fit: BoxFit.contain,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 11.h,
              right: 11.w,
              width: 40.w,
              height: 40.w,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24.r),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0x4D001D3D),
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.string(
                      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14 4H20V10M10 20H4V14M20 4L14 10M4 20L10 14" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                      width: 24.w,
                      height: 24.w,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 46.h,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: Container(
                    color: const Color(0x4D001D3D),
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      AppLocalizations.of(context).bankDepositSample,
                      style: AppTextStyleSU.semiBold16(Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyleSU.regular18(AppColors.subTextColor),
            ),
          ),
          Text(value, style: AppTextStyleSU.regular18(AppColors.primaryText)),
        ],
      ),
    );
  }
}
