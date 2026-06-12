import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:share_plus/share_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';

class CreditReportDetailPage extends StatefulWidget {
  /// Full HTML report URL (from the screening response) to render in a WebView.
  final String? htmlReportUrl;

  /// PDF report URL (from the screening response) used by "Download Report".
  final String? reportUrl;

  const CreditReportDetailPage({super.key, this.htmlReportUrl, this.reportUrl});

  @override
  State<CreditReportDetailPage> createState() => _CreditReportDetailPageState();
}

class _CreditReportDetailPageState extends State<CreditReportDetailPage> {
  WebViewController? _reportController;

  /// True while the report WebView is still loading its page.
  bool _isWebLoading = true;

  /// True while the PDF report is being downloaded.
  bool _isDownloading = false;

  bool get _showReport =>
      widget.htmlReportUrl != null && widget.htmlReportUrl!.isNotEmpty;

  bool get _canDownload =>
      widget.reportUrl != null && widget.reportUrl!.isNotEmpty;

  /// Hides the back control rendered *inside* the SingleKey HTML report
  /// (we already have an app-bar back button). Best-effort: targets links /
  /// buttons whose text or aria-label is "back".
  static const _hideInReportBackJs = '''
(function () {
  try {
    var nodes = document.querySelectorAll('a, button, [role="button"]');
    nodes.forEach(function (el) {
      var t = (el.innerText || el.textContent || '').trim().toLowerCase();
      var a = (el.getAttribute('aria-label') || '').toLowerCase();
      if (t === 'back' || t === '< back' || t === '← back' || a.indexOf('back') !== -1) {
        el.style.display = 'none';
      }
    });
  } catch (e) {}
})();
''';

  @override
  void initState() {
    super.initState();
    if (_showReport) {
      _reportController = _buildReportController(widget.htmlReportUrl!);
    }
  }

  WebViewController _buildReportController(String url) {
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white);
    controller.setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (_) {
          controller.runJavaScript(_hideInReportBackJs);
          if (mounted) setState(() => _isWebLoading = false);
        },
        onWebResourceError: (error) {
          if ((error.isForMainFrame ?? true) && mounted) {
            setState(() => _isWebLoading = false);
          }
        },
      ),
    );
    controller.loadRequest(Uri.parse(url));
    return controller;
  }

  /// Downloads the PDF report ([CreditReportDetailPage.reportUrl]) to a temp
  /// file and opens the share sheet so the user can save it to the device.
  Future<void> _downloadReport() async {
    final url = widget.reportUrl;
    if (url == null || url.isEmpty) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).creditReportNotAvailable,
        type: ToastType.error,
      );
      return;
    }
    if (_isDownloading) return;

    setState(() => _isDownloading = true);
    String? filePath;
    try {
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      filePath = '${directory.path}/credit_report_$timestamp.pdf';

      await Dio().download(url, filePath);

      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('Downloaded file not found');
      }

      await Share.shareXFiles(
        [XFile(filePath)],
        text: AppLocalizations.of(context).creditReportTitle,
      );
    } on DioException catch (e) {
      ShowAppMessage.showToast(
        'Failed to download report: ${e.message ?? 'Network error'}',
        type: ToastType.error,
      );
    } catch (e) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).creditReportDownloadFailed,
        type: ToastType.error,
      );
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: 20,
            color: AppColors.primaryText,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context).creditReportTitle,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        centerTitle: true,
        actions: [
          if (_isDownloading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.newPrimaryColor,
                  ),
                ),
              ),
            )
          else
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: AppColors.primaryText),
              onSelected: (value) {
                if (value == 'download') _downloadReport();
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'download',
                  enabled: _canDownload,
                  child: Text(
                    AppLocalizations.of(context).creditReportDownloadReport,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (!_showReport) {
      return Center(
        child: Text(
          AppLocalizations.of(context).creditReportNotAvailable,
          style: AppTextStyleSU.regular16(AppColors.textSecondary),
        ),
      );
    }

    return Stack(
      children: [
        WebViewWidget(controller: _reportController!),
        if (_isWebLoading)
          const Center(
            child: CircularProgressIndicator(
              color: AppColors.newPrimaryColor,
            ),
          ),
      ],
    );
  }
}
