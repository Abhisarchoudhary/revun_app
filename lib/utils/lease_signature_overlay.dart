import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:revun/models/my_stays/document_signatures.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// Renders submitted signatures onto the lease PDF so they are visible in the
/// viewer. Shared by the document-signing screens (the reserve-flow
/// `OfferToLeaseView` and the reserve-property `OfferSignAgreementPage`) so
/// both render signatures identically.
class LeaseSignatureOverlay {
  const LeaseSignatureOverlay._();

  static const String leaseAssetPath =
      'assets/legal/ontario_agreement_to_lease_res.pdf';

  /// The unsigned lease PDF bundled with the app.
  static Future<Uint8List> loadRawPdf() async {
    final data = await rootBundle.load(leaseAssetPath);
    return data.buffer.asUint8List();
  }

  /// Draws each signed signer's signature image onto [pdfBytes] at the position
  /// reported by the API. Returns [pdfBytes] unchanged when there is nothing to
  /// overlay (no signed signer carries both a URL and a position).
  static Future<Uint8List> overlaySignatures(
    Uint8List pdfBytes,
    List<DocumentSigner> signers,
  ) async {
    final signed = signers
        .where(
          (s) =>
              s.isSigned &&
              s.signatureUrl != null &&
              s.signaturePosition != null,
        )
        .toList();
    if (signed.isEmpty) return pdfBytes;

    final document = PdfDocument(inputBytes: pdfBytes);
    final dio = Dio();

    for (final signer in signed) {
      final pos = signer.signaturePosition!;
      // API uses 1-based page index.
      final pageIndex = pos.page - 1;
      if (pageIndex < 0 || pageIndex >= document.pages.count) continue;

      Uint8List? imageBytes;
      try {
        final response = await dio.get<List<int>>(
          signer.signatureUrl!,
          options: Options(responseType: ResponseType.bytes),
        );
        imageBytes = Uint8List.fromList(response.data!);
      } catch (_) {
        continue;
      }

      final page = document.pages[pageIndex];
      final pageHeight = page.size.height;

      // PDF origin is bottom-left; Syncfusion graphics uses top-left.
      final topY = pageHeight - pos.y - pos.height;

      page.graphics.drawImage(
        PdfBitmap(imageBytes),
        Rect.fromLTWH(pos.x, topY, pos.width, pos.height),
      );
    }

    final result = Uint8List.fromList(await document.save());
    document.dispose();
    return result;
  }

  /// Loads the lease PDF with the signatures of [signers] already drawn in.
  static Future<Uint8List> loadSignedPdf(List<DocumentSigner> signers) async {
    final raw = await loadRawPdf();
    return overlaySignatures(raw, signers);
  }
}
