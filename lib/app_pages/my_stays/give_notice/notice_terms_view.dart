import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/pages/signature/signature_page.dart';
import 'package:revun/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:revun/app_pages/my_stays/give_notice/forward_mail_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class NoticeTermsView extends StatefulWidget {
  final NoticeType noticeType;
  final DateTime terminationDate;
  final Offer? offer;
  final String? reasonForLeaving;
  final String? writeReason;
  final void Function(BuildContext)? onSign;

  const NoticeTermsView({
    super.key,
    required this.noticeType,
    required this.terminationDate,
    this.offer,
    this.reasonForLeaving,
    this.writeReason,
    this.onSign,
  });

  @override
  State<NoticeTermsView> createState() => _NoticeTermsViewState();
}

class _NoticeTermsViewState extends State<NoticeTermsView> {
  Uint8List? _pdfBytes;
  bool _isLoading = true;
  final ValueNotifier<bool> _isExpanded = ValueNotifier<bool>(false);
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

  String get _pdfPath =>
      widget.noticeType == NoticeType.n8
          ? 'assets/legal/form_400.pdf'
          : 'assets/legal/form_of_lease.pdf';

  String get _noticeLabel =>
      widget.noticeType == NoticeType.n8 ? 'N8 Notice' : 'N11 Notice';

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  @override
  void dispose() {
    _isExpanded.dispose();
    super.dispose();
  }

  Future<void> _loadPdf() async {
    final bytes = await rootBundle.load(_pdfPath);
    setState(() {
      _pdfBytes = bytes.buffer.asUint8List();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).noticeTermsGiveNotice),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: AppCommonButton(
            text: AppLocalizations.of(context).noticeTermsClickToSign,
            backgroundColor: AppColors.newPrimaryColor,
            borderColor: AppColors.newPrimaryColor,
            width: double.infinity,
            height: 50.h,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => SignatureScreen(
                        submitText: AppLocalizations.of(context).noticeTermsSubmit,
                        showSteps: false,
                        onSubmit: (String signature, String signatureType) {
                          if (!mounted) return;
                          if (widget.onSign != null) {
                            widget.onSign!(context);
                            return;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => ForwardMailView(
                                    noticeType: widget.noticeType,
                                    terminationDate: widget.terminationDate,
                                    offer: widget.offer,
                                    reasonForLeaving: widget.reasonForLeaving,
                                    writeReason: widget.writeReason,
                                  ),
                            ),
                          );
                        },
                      ),
                ),
              );
            },
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: ValueListenableBuilder<bool>(
          valueListenable: _isExpanded,
          builder: (context, isExpanded, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                RichText(
                  text: TextSpan(
                    text: AppLocalizations.of(context).noticeTermsTitle,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                    children: [
                      TextSpan(
                        text: _noticeLabel,
                        style: AppTextStyleSU.semiBold24(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                24.verticalSpace,
                if (isExpanded)
                  Expanded(child: _buildPdfContainer(isExpanded))
                else
                  SizedBox(
                    height: 500.h,
                    child: _buildPdfContainer(isExpanded),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPdfContainer(bool isExpanded) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            child:
                _isLoading
                    ? Center(
                      child: CircularProgressIndicator(
                        color: AppColors.newPrimaryColor,
                      ),
                    )
                    : ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: SfPdfViewer.memory(
                        _pdfBytes!,
                        key: _pdfViewerKey,
                        canShowPageLoadingIndicator: true,
                      ),
                    ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: () => _isExpanded.value = !_isExpanded.value,
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16.r),
                  bottomRight: Radius.circular(16.r),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                  child: Container(
                    height: 48.h,
                    color: Colors.white,
                    alignment: Alignment.center,
                    child: Text(
                      isExpanded
                          ? AppLocalizations.of(context).noticeTermsShowLess
                          : AppLocalizations.of(context).noticeTermsShowMore,
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
