import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rypm_app/app_pages/add_property/pages/signature/signature_page.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:syncfusion_flutter_signaturepad/signaturepad.dart';

class OfferSignAgreementPage extends StatefulWidget {
  const OfferSignAgreementPage({super.key});

  @override
  State<OfferSignAgreementPage> createState() => _OfferSignAgreementPageState();
}

class _OfferSignAgreementPageState extends State<OfferSignAgreementPage> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

  final GlobalKey<SfSignaturePadState> _signatureKey = GlobalKey();
  String? signedPdfPath;
  Uint8List? _pdfBytes;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    final data = await rootBundle.load(
      'assets/legal/ontario_agreement_to_lease_res.pdf',
    );
    setState(() {
      _pdfBytes = data.buffer.asUint8List();
      _isLoading = false;
    });
  }

  void _openSignaturePad(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(),
                ),
                child: SfSignaturePad(
                  key: _signatureKey,
                  backgroundColor: Colors.white,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton(
                    onPressed: () => _signatureKey.currentState?.clear(),
                    child: Text("Clear"),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final image = await _signatureKey.currentState!.toImage(
                        pixelRatio: 3.0,
                      );
                      Navigator.pop(context, image);
                    },
                    child: Text("Done"),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ).then((signatureImage) {
      if (signatureImage != null) {
        _addSignatureToPdf(signatureImage);
      }
    });
  }

  // Future<void> _addSignatureToPdf(ui.Image signature) async {
  //   final document = PdfDocument(
  //     inputBytes: await File('assets/legal/offer_sign_agreement.pdf').readAsBytes(),
  //   );
  //
  //   final page = document.pages[0];
  //
  //   final bytes = await signature.toByteData(
  //     format: ui.ImageByteFormat.png,
  //   );
  //
  //   final PdfBitmap bitmap = PdfBitmap(bytes!.buffer.asUint8List());
  //
  //   page.graphics.drawImage(
  //     bitmap,
  //     Rect.fromLTWH(100, 400, 150, 60), // X, Y, Width, Height
  //   );
  //
  //   final signedBytes = await document.save();
  //   document.dispose();
  //
  //   final file = File('assets/legal/offer_sign_agreement.pdf');
  //   await file.writeAsBytes(signedBytes);
  // }

  Future<List<int>> loadPdfFromAssets() async {
    final data = await rootBundle.load('assets/legal/offer_sign_agreement.pdf');
    return data.buffer.asUint8List();
  }

  Future<void> _addSignatureToPdf(ui.Image signature) async {
    final document = PdfDocument(inputBytes: await loadPdfFromAssets());

    final page = document.pages[0];

    final bytes = await signature.toByteData(format: ui.ImageByteFormat.png);

    final PdfBitmap bitmap = PdfBitmap(bytes!.buffer.asUint8List());

    page.graphics.drawImage(bitmap, Rect.fromLTWH(100, 400, 150, 60));

    final signedBytes = await document.save();
    document.dispose();

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/signed.pdf');
    await file.writeAsBytes(signedBytes);

    setState(() {
      signedPdfPath = file.path;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: AppCommonButton(
              width: double.infinity,
              text: "Click to sign",
              backgroundColor: AppColors.newPrimaryColor,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => SignatureScreen(
                          submitText: "Submit",
                          onSubmit: (String signature) {},
                        ),
                  ),
                );
                // _openSignaturePad(context);
              },
            ),
          ),
          42.verticalSpace,
        ],
      ),
      appBar: CommonAppbar(title: "Lease Agreement", actions: []),
      body:
          signedPdfPath != null
              ? SfPdfViewer.file(File(signedPdfPath!), key: _pdfViewerKey)
              : _isLoading || _pdfBytes == null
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
    );
  }
}
