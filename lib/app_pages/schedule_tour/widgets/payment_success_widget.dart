import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/singlekey_service.dart';
import 'package:revun/app_pages/schedule_tour/widgets/credit_report_widget.dart';
import 'package:revun/app_pages/schedule_tour/widgets/screening_webview_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class PaymentSuccessWidget extends StatefulWidget {
  final Map<String, dynamic>? arguments;
  const PaymentSuccessWidget({super.key, this.arguments});

  @override
  State<PaymentSuccessWidget> createState() => _PaymentSuccessWidgetState();
}

class _PaymentSuccessWidgetState extends State<PaymentSuccessWidget> {
  @override
  void initState() {
    super.initState();
    _startScreeningFlow();
  }

  /// After the dummy payment succeeds we kick off the SingleKey screening,
  /// then open the returned `tenant_form_url` in an in-app WebView. Once the
  /// user closes the form we continue the original navigation flow.
  ///
  /// The screening only belongs to the Documents-Vault credit report flow.
  /// When the payment came from anywhere else (tours / stays / roommate), we
  /// skip the screening entirely and just return back.
  Future<void> _startScreeningFlow() async {
    // Let the success state stay visible briefly.
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final isDocumentVault =
        widget.arguments?['creditReportFor'] ==
        CreditReportFor.documentVault.name;
    if (!isDocumentVault) {
      _continueFlow();
      return;
    }

    final response = await SingleKeyService.startScreening();
    if (!mounted) return;

    final formUrl = response?.data?.tenantFormUrl;
    if (formUrl != null && formUrl.isNotEmpty) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ScreeningWebViewPage(
            url: formUrl,
            pollForCompletion: true,
          ),
        ),
      );
      if (!mounted) return;
    }

    _continueFlow();
  }

  void _continueFlow() {
    // The credit-report sub-flow (credit report → payment → success) collapses
    // back to the screen that spawned it. payment → success was a replacement,
    // so popping until the credit report route — then once more — returns to
    // the original spawner regardless of how many screens were shown in between
    // (no brittle fixed pop count).
    Navigator.of(context).popUntil(
      (route) => route.settings.name == AppRoutes.creditReportWidget,
    );
    if (widget.arguments?['isRoommate'] == true) {
      Navigator.of(context).pop();
      Navigator.of(context).pushNamed(AppRoutes.roommateSourceOfIncomeView);
    } else {
      // Deliver success to the awaiting spawner so it can start the next flow.
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.string('''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 24L21 30L33 18M44 24C44 35.0457 35.0457 44 24 44C12.9543 44 4 35.0457 4 24C4 12.9543 12.9543 4 24 4C35.0457 4 44 12.9543 44 24Z" stroke="#5EA500" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
            20.verticalSpace,
            Text(
              AppLocalizations.of(context).scheduleTourPaymentComplete,
              style: AppTextStyleSU.semiBold20(Color(0xFF5EA500)),
              textAlign: TextAlign.center,
            ),
            12.verticalSpace,
            Text(
              AppLocalizations.of(context).scheduleTourPaymentNoFurtherAction,
              style: AppTextStyleSU.regular16(Color(0xFF5EA500)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
