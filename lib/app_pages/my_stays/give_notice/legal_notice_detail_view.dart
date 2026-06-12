import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class LegalNoticeDetailView extends StatefulWidget {
  final String formCode;
  final String pdfPath;

  const LegalNoticeDetailView({
    super.key,
    required this.formCode,
    required this.pdfPath,
  });

  @override
  State<LegalNoticeDetailView> createState() => _LegalNoticeDetailViewState();
}

class _LegalNoticeDetailViewState extends State<LegalNoticeDetailView> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  Uint8List? _pdfBytes;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    final bytes = await rootBundle.load(widget.pdfPath);
    setState(() {
      _pdfBytes = bytes.buffer.asUint8List();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Form ${widget.formCode}"),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
        color: Colors.white,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: AppTextStyleSU.regular14(AppColors.primaryText),
                  children: [
                    TextSpan(text: AppLocalizations.of(context).legalNoticeClickPrefix),
                    TextSpan(
                      text: AppLocalizations.of(context).legalNoticeSendReminderEmphasis,
                      style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                    ),
                    TextSpan(text: AppLocalizations.of(context).legalNoticeRemindAllParties),
                  ],
                ),
              ),
              16.verticalSpace,
              GestureDetector(
                onTap: () {},
                child: Container(
                  height: 50.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: AppColors.newPrimaryColor,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.string(
                        '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.79389 17.4974C8.3815 18.016 9.15337 18.3307 9.99874 18.3307C10.8441 18.3307 11.616 18.016 12.2036 17.4974M1.91032 4.84731C1.89836 3.63785 2.55043 2.50843 3.60383 1.91406M18.0839 4.84731C18.0958 3.63785 17.4437 2.50844 16.3903 1.91407M14.9987 6.66406C14.9987 5.33798 14.472 4.06621 13.5343 3.12853C12.5966 2.19085 11.3248 1.66406 9.99874 1.66406C8.67266 1.66406 7.40089 2.19085 6.46321 3.12853C5.52553 4.06621 4.99874 5.33798 4.99874 6.66406C4.99874 9.23922 4.34913 11.0024 3.62346 12.1686C3.01135 13.1523 2.70529 13.6442 2.71651 13.7814C2.72894 13.9333 2.76113 13.9912 2.88356 14.082C2.99413 14.1641 3.49257 14.1641 4.48945 14.1641H15.508C16.5049 14.1641 17.0034 14.1641 17.1139 14.082C17.2364 13.9912 17.2685 13.9333 17.281 13.7814C17.2922 13.6442 16.9861 13.1523 16.374 12.1686C15.6484 11.0024 14.9987 9.23922 14.9987 6.66406Z" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                        height: 20.h,
                        width: 20.w,
                      ),
                      12.horizontalSpace,
                      Text(
                        AppLocalizations.of(context).legalNoticeSendReminder,
                        style: AppTextStyleSU.semiBold18(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Review ",
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                  TextSpan(
                    text: "Form ${widget.formCode}",
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            Container(
              height: 500.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: AppColors.fieldBorderColor,
                  width: 1.5,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: _isLoading || _pdfBytes == null
                  ? Center(
                      child: CircularProgressIndicator(
                        color: AppColors.newPrimaryColor,
                      ),
                    )
                  : SfPdfViewer.memory(
                      _pdfBytes!,
                      key: _pdfViewerKey,
                      canShowPageLoadingIndicator: true,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
