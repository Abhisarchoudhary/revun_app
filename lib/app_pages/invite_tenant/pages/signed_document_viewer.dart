import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class SignedDocumentViewer extends StatefulWidget {
  final String documentName;
  final String assetPath;

  const SignedDocumentViewer({
    super.key,
    required this.documentName,
    required this.assetPath,
  });

  @override
  State<SignedDocumentViewer> createState() => _SignedDocumentViewerState();
}

class _SignedDocumentViewerState extends State<SignedDocumentViewer> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  Uint8List? _pdfBytes;
  bool _isLoading = true;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    final bytes = await rootBundle.load(widget.assetPath);
    setState(() {
      _pdfBytes = bytes.buffer.asUint8List();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: widget.documentName),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text:
                        "${AppLocalizations.of(context).signedDocumentReview} ",
                    style: AppTextStyleSU.semiBold23(AppColors.primaryText),
                  ),
                  TextSpan(
                    text: widget.documentName,
                    style: AppTextStyleSU.semiBold23(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            Container(
              height: _isExpanded ? 800.h : 634.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: AppColors.fieldBorderColor,
                  width: 1.5,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  if (_isLoading || _pdfBytes == null)
                    Center(
                      child: CircularProgressIndicator(
                        color: AppColors.newPrimaryColor,
                      ),
                    )
                  else
                    SfPdfViewer.memory(
                      _pdfBytes!,
                      key: _pdfViewerKey,
                      canShowPageLoadingIndicator: true,
                    ),
                  if (!_isExpanded)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _isExpanded = true;
                          });
                        },
                        child: Container(
                          height: 48.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            AppLocalizations.of(context).signedDocumentShowMore,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
