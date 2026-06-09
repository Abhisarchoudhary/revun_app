import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:revun/api/api_service/singlekey_service.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/image_path.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Opens the SingleKey tenant screening form (returned as `tenant_form_url`
/// from the screening/start API) inside an in-app WebView.
class ScreeningWebViewPage extends StatefulWidget {
  final String url;
  final String title;

  /// When true, polls the screenings list while open and automatically pops
  /// (returning `true`) once the screening reaches COMPLETE — i.e. the user
  /// has finished the form and the report is ready.
  final bool pollForCompletion;

  const ScreeningWebViewPage({
    super.key,
    required this.url,
    this.title = 'Credit Report',
    this.pollForCompletion = false,
  });

  @override
  State<ScreeningWebViewPage> createState() => _ScreeningWebViewPageState();
}

class _ScreeningWebViewPageState extends State<ScreeningWebViewPage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  Timer? _completionPollTimer;
  static const _pollInterval = Duration(seconds: 5);

  void _log(String message) => developer.log(message, name: 'ScreeningWebView');

  void _hideLoader() {
    if (mounted && _isLoading) setState(() => _isLoading = false);
  }

  /// Polls the screenings list; once a COMPLETE screening with a report
  /// appears, closes this WebView and returns to the previous screen.
  Future<void> _checkCompletion() async {
    final response = await SingleKeyService.getScreenings();
    if (!mounted) return;
    if (response?.completedWithReport != null) {
      _completionPollTimer?.cancel();
      _completionPollTimer = null;
      _log('Screening COMPLETE — closing WebView');
      Navigator.of(context).pop(true);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.pollForCompletion) {
      _completionPollTimer = Timer.periodic(
        _pollInterval,
        (_) => _checkCompletion(),
      );
    }
    _log('Loading url: ${widget.url}');
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      // Some web apps serve a blank page to the default WebView user agent;
      // pretend to be a regular mobile browser.
      ..setUserAgent(
        'Mozilla/5.0 (Linux; Android 12) AppleWebKit/537.36 (KHTML, like Gecko) '
        'Chrome/120.0.0.0 Mobile Safari/537.36',
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            _log('onPageStarted: $url');
            if (mounted) setState(() => _isLoading = true);
          },
          onProgress: (progress) {
            _log('onProgress: $progress');
            // Hide the loader once the page is mostly rendered, in case
            // onPageFinished never fires (e.g. long-polling SPAs).
            if (progress >= 80) _hideLoader();
          },
          onPageFinished: (url) {
            _log('onPageFinished: $url');
            _hideLoader();
          },
          onWebResourceError: (error) {
            _log(
              'onWebResourceError: ${error.errorCode} ${error.description} '
              '(url: ${error.url}, isForMainFrame: ${error.isForMainFrame})',
            );
            // Don't keep the user staring at a spinner on a failed load.
            if (error.isForMainFrame ?? true) _hideLoader();
          },
          onHttpError: (error) {
            _log('onHttpError: ${error.response?.statusCode} ${error.request?.uri}');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  void dispose() {
    _completionPollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: widget.title,
        iconHeight: 40,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(
                color: AppColors.newPrimaryColor,
              ),
            ),
        ],
      ),
    );
  }
}
