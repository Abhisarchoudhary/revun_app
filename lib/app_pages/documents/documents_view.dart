import 'dart:async';
import 'dart:ui' as ui;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:revun/api/api_service/singlekey_service.dart';
import 'package:revun/app_pages/schedule_tour/widgets/screening_webview_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/direct_deposit_from/direct_deposit_form_page.dart';
import 'package:revun/app_pages/documents/pages/flexible_image_widget.dart';
import 'package:revun/app_pages/documents/pages/government/government_camera_view.dart';
import 'package:revun/app_pages/documents/pages/income_verification/income_newPage.dart';
import 'package:revun/app_pages/documents/pages/pay_stubs/pay_stubs_newPage.dart';
import 'package:revun/app_pages/identity_verification/id_upload_view.dart';
import 'package:revun/app_pages/personal_information/cubit/personal_information_cubit.dart';
import 'package:revun/app_pages/schedule_tour/widgets/credit_generating_dialog.dart';
import 'package:revun/app_pages/schedule_tour/widgets/credit_report_widget.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/delete_dialog.dart';
import 'package:revun/common_widget/feature_onboarding_overlay.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../common_widget/app_loader.dart';
import '../source_of_income/cubit/source_of_icome_cubit.dart';
import '../source_of_income/cubit/source_of_income_state.dart';

part 'pages/government/canadian_id_info_dialog.dart';
part 'pages/government/government_ids_dialog.dart';
part 'pages/government/secondary_id_info_dialog.dart';
part 'widgets/doc_dialog_row.dart';
part 'widgets/doc_row.dart';

class DocumentsView extends StatefulWidget {
  const DocumentsView({super.key});

  @override
  State<DocumentsView> createState() => _DocumentsViewState();
}

class _DocumentsViewState extends State<DocumentsView> {
  bool _isLoading = true;

  /// SingleKey screening polling state.
  Timer? _screeningPollTimer;
  bool _screeningComplete = false;
  String? _reportUrl;
  String? _pdfReportUrl;

  /// tenant_form_url of a PENDING screening (form not finished yet).
  String? _pendingFormUrl;

  static const _screeningPollInterval = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    _initializeDocuments();
    _checkScreeningStatus();
  }

  @override
  void dispose() {
    _screeningPollTimer?.cancel();
    super.dispose();
  }

  /// After payment we continuously poll the screenings list until a COMPLETE
  /// BACKGROUND_CHECK with an HTML report appears. Until then the screening is
  /// treated as pending (tapping Credit Report shows the generating dialog);
  /// once complete, tapping opens the report in a new page.
  void _startScreeningPolling() {
    _screeningPollTimer?.cancel();

    _screeningPollTimer = Timer.periodic(
      _screeningPollInterval,
      (_) => _checkScreeningStatus(),
    );
  }

  Future<void> _checkScreeningStatus() async {
    print("Polling screenings list for status...");
    final response = await SingleKeyService.getScreenings();
    if (!mounted) return;

    final completed = response?.completedWithReport;
    if (completed != null) {
      _screeningPollTimer?.cancel();
      _screeningPollTimer = null;
      setState(() {
        _screeningComplete = true;
        _reportUrl = completed.reportData?.htmlReportUrl;
        _pdfReportUrl = completed.reportData?.reportUrl;
        _pendingFormUrl = null;
      });
      return;
    }

    // Not complete yet — remember the pending screening's form url (if any)
    // so the user can resume it from the Credit Report tab.
    setState(() => _pendingFormUrl = response?.pendingWithForm?.tenantFormUrl);
  }

  /// Decides what the Credit Report tab does based on the current screening:
  /// - COMPLETE  → open the report page.
  /// - PENDING   → reopen the screening form (tenant_form_url) in a WebView,
  ///               which auto-closes once the screening completes.
  /// - otherwise → "report is generating" dialog.
  Future<void> _openCreditReportOrPending() async {
    final reportUrl = _reportUrl;
    if (_screeningComplete && reportUrl != null && reportUrl.isNotEmpty) {
      NavigationService.navigateTo(
        AppRoutes.creditReportDetailPage,
        arguments: {"htmlReportUrl": reportUrl, "reportUrl": _pdfReportUrl},
      );
      return;
    }

    final formUrl = _pendingFormUrl;
    if (formUrl != null && formUrl.isNotEmpty) {
      final completed = await Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (_) =>
                  ScreeningWebViewPage(url: formUrl, pollForCompletion: true),
        ),
      );
      if (!mounted) return;
      // Form finished → refresh and open the report if it's ready.
      if (completed == true) {
        await _checkScreeningStatus();
        if (mounted) _openCreditReportOrPending();
      }
      return;
    }

    CreditGeneratingDialog.show(
      context,
      showunderline: false,
      onDonePressed: () {},
    );
  }

  Future<void> _initializeDocuments() async {
    // First, initialize the documents structure
    context.read<DocumentsCubit>().init();

    // Then load documents from API
    await context.read<DocumentsCubit>().loadDocumentsFromAPI(context);
    await context.read<SourceOfIncomeCubit>().loadAllIncomeData();
    setState(() {
      _isLoading = false;
    });
  }

  /// Returns true when the user has at least one "Self-employed" entry in their
  /// source of income list. Drives the enabled (primary-colored) state of the
  /// Corporate section documents.
  bool _hasSelfEmployedIncome() {
    final incomeList =
        context.read<SourceOfIncomeCubit>().state.sourceOfIncomeList ?? [];
    return incomeList.any(
      (income) => income.sourceOfIncomeType == SourceOfIncomeType.selfEmployed,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).documentsVaultTitle,
        ),
        body: Center(child: AppLoader()),
      );
    }
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.documentsOnboardingSeen,
      pages: _documentsOnboardingPages(),
      child: Scaffold(
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).documentsVaultTitle,
        ),
        body: BlocBuilder<DocumentsCubit, DocumentsState>(
          builder: (context, state) {
            // Calculate document counts
            int governmentIdCount = _getGovernmentIdCount(state);
            int payStubsCount = _getPayStubsCount(state);
            int vehicleCount = _getVehicleDocsCount(state);
            int incomeVerificationCount = _getIncomeVerificationCount(state);
            int bankStatementsCount = _getBankStatementsCount(state);

            return SingleChildScrollView(
              child: Column(
                children: [
                  20.verticalSpace,
                  Image.asset(
                    ImagePath.personalDocumentsImage,
                    height: 220.h,
                    width: double.infinity,
                    // width: 393.w,
                    fit: BoxFit.cover,
                  ),

                  32.verticalSpace,

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context).documentsPersonal,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryText,
                          ),
                        ),

                        20.verticalSpace,
                        DocRow(
                          color: AppColors.primaryColor,
                          assetPath: ImagePath.governmentIdIcon,
                          iconHeight: 32.h,
                          iconWidth: 32.w,
                          // currentStep: 0,
                          totalSteps: 2,
                          currentStep: (governmentIdCount / 2).round(),
                          status:
                              governmentIdCount == 4
                                  ? DocumentStatus.verified
                                  : DocumentStatus.required,
                          title:
                              AppLocalizations.of(
                                context,
                              ).documentsGovernmentId,
                          onTileTap: () {
                            showDownloadOption = true;
                            isGovernmentIdTileTapped = true;
                            NavigationService.navigateTo(
                              AppRoutes.verificationOnboardView,
                            );
                          },
                          onIconTap: () {},
                        ),
                        16.verticalSpace,
                        DocRow(
                          color: AppColors.primaryColor,
                          assetPath: ImagePath.immigrationDocumentIcon,
                          iconHeight: 32.h,
                          iconWidth: 32.w,
                          // currentStep: 0,
                          totalSteps: 2,
                          currentStep: (governmentIdCount / 2).round(),
                          status:
                              governmentIdCount == 4
                                  ? DocumentStatus.verified
                                  : DocumentStatus.required,
                          title:
                              AppLocalizations.of(context).documentsImmigration,
                          onTileTap: () {
                            NavigationService.navigateTo(
                              AppRoutes.immigrationPage,
                            );
                          },
                          onIconTap: () {
                            // context.read<DocumentsCubit>().openGovernmentIDsDialog(
                            //   context,
                            // );
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (context) {
                            //       return DocumentsNewPageView();
                            //     },
                            //   ),
                            // );
                          },
                        ),
                        16.verticalSpace,
                        DocRow(
                          color: AppColors.primaryColor,
                          assetPath: ImagePath.creditReportIcon,
                          iconHeight: 32.h,
                          iconWidth: 32.w,
                          // currentStep: 0,
                          totalSteps: 2,
                          currentStep: (governmentIdCount / 2).round(),
                          status:
                              governmentIdCount == 4
                                  ? DocumentStatus.verified
                                  : DocumentStatus.required,
                          title:
                              AppLocalizations.of(
                                context,
                              ).documentsCreditReport,
                          onTileTap: () async {
                            // A screening already exists (from the init poll):
                            // COMPLETE → open the report, PENDING → reopen the
                            // screening form (tenant_form_url) in a WebView.
                            if (_screeningComplete ||
                                (_pendingFormUrl != null &&
                                    _pendingFormUrl!.isNotEmpty)) {
                              _openCreditReportOrPending();
                              return;
                            }
                            // No screening yet → run the payment / screening
                            // flow. Its form WebView auto-closes once complete.
                            final result = await NavigationService.navigateTo(
                              AppRoutes.creditReportWidget,
                              arguments: {
                                "creditReportFor":
                                    CreditReportFor.documentVault.name,
                              },
                            );
                            if (result == true && mounted) {
                              // After the form, poll until the report is ready
                              // and show the current state.
                              _checkScreeningStatus();
                              _startScreeningPolling();
                              _openCreditReportOrPending();
                            }
                          },
                          onIconTap: () {},
                        ),
                        16.verticalSpace,

                        DocRow(
                          color: AppColors.primaryColor,
                          assetPath: ImagePath.incomeVerificationLetterIcon,
                          iconHeight: 28.h,
                          iconWidth: 28.w,
                          currentStep: incomeVerificationCount,
                          totalSteps: 2,
                          status:
                              incomeVerificationCount == 2
                                  ? DocumentStatus.verified
                                  : DocumentStatus.required,
                          title:
                              AppLocalizations.of(
                                context,
                              ).documentsIncomeVerificationLetter,
                          onTileTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return IncomeNewPageView();
                                },
                              ),
                            );
                            // context
                            //     .read<DocumentsCubit>()
                            //     .openIncomeVerificationPreviewPage(context);
                          },
                          onIconTap: () {
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (context) {
                            //       return IncomeNewPageView();
                            //     },
                            //   ),
                            // );
                            // context
                            //     .read<DocumentsCubit>()
                            //     .openIncomeVerificationDialog(context);
                          },
                        ),
                        16.verticalSpace,
                        DocRow(
                          color: AppColors.primaryColor,
                          assetPath: ImagePath.payStubs,
                          iconHeight: 32.h,
                          iconWidth: 32.w,
                          currentStep: (payStubsCount / 2).round(),
                          totalSteps: 3,
                          status:
                              payStubsCount == 6
                                  ? DocumentStatus.verified
                                  : DocumentStatus.required,
                          title: AppLocalizations.of(context).documentsPayStubs,
                          onTileTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return PayStubsNewPageView();
                                },
                              ),
                            );
                            // context.read<DocumentsCubit>().openPayStubsPreviewPage(
                            //   context,
                            // );
                          },
                          onIconTap: () {
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (context) {
                            //       return PayStubsNewPageView();
                            //     },
                            //   ),
                            // );
                            // context.read<DocumentsCubit>().openPayStubsDialog(
                            //   context,
                            // );
                          },
                        ),

                        16.verticalSpace,
                        DocRow(
                          color: AppColors.primaryColor,
                          iconHeight: 21.33.h,
                          iconWidth: 26.67.w,
                          assetPath: ImagePath.ownershipVehicle,
                          currentStep: vehicleCount,
                          totalSteps: 2,
                          status:
                              vehicleCount == 2
                                  ? DocumentStatus.verified
                                  : DocumentStatus.required,
                          title:
                              AppLocalizations.of(
                                context,
                              ).documentsOwnershipOfVehicle,
                          onIconTap: () {
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (context) {
                            //       return VehicleNewPageView();
                            //     },
                            //   ),
                            // );
                            // context.read<DocumentsCubit>().openVehicleIDsDialog(
                            //   context,
                            // );
                          },
                          onTileTap: () {
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (context) {
                            //       return VehicleNewPageView();
                            //     },
                            //   ),
                            // );
                            context
                                .read<DocumentsCubit>()
                                .openVehiclePreviewPage(context);
                          },
                        ),

                        16.verticalSpace,
                        DocRow(
                          color: AppColors.primaryColor,
                          iconHeight: 24.h,
                          iconWidth: 24.w,
                          assetPath: ImagePath.bankDetailsIcon,
                          currentStep: bankStatementsCount,
                          totalSteps: 3,
                          status:
                              bankStatementsCount == 3
                                  ? DocumentStatus.verified
                                  : DocumentStatus.required,
                          title:
                              AppLocalizations.of(
                                context,
                              ).documentsBankStatements,
                          onTileTap: () {
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (context) {
                            //       return BankStatementsNewPageView();
                            //     },
                            //   ),
                            // );
                            context
                                .read<DocumentsCubit>()
                                .openBankStatementsPreviewPage(context);
                          },
                          onIconTap: () {
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (context) {
                            //       return BankStatementsNewPageView();
                            //     },
                            //   ),
                            // );
                            // context.read<DocumentsCubit>().openBankStatementsDialog(
                            //   context,
                            // );
                          },
                        ),
                        16.verticalSpace,
                        DocRow(
                          color: AppColors.primaryColor,
                          iconHeight: 28.67.h,
                          iconWidth: 27.39.w,
                          assetPath: ImagePath.directDepositIcon,
                          currentStep: bankStatementsCount,
                          totalSteps: 3,
                          status:
                              bankStatementsCount == 3
                                  ? DocumentStatus.verified
                                  : DocumentStatus.required,
                          title:
                              AppLocalizations.of(
                                context,
                              ).documentsDirectDepositForm,
                          onTileTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return DirectDepositFormPage();
                                },
                              ),
                            );
                            // context
                            //     .read<DocumentsCubit>()
                            //     .openBankStatementsPreviewPage(context);
                          },
                          onIconTap: () {
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (context) {
                            //       return BankStatementsNewPageView();
                            //     },
                            //   ),
                            // );
                            // context.read<DocumentsCubit>().openBankStatementsDialog(
                            //   context,
                            // );
                          },
                        ),
                        40.verticalSpace,

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            RichText(
                              text: TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).documentsCorporate,
                                style: AppTextStyleSU.semiBold24(
                                  _hasSelfEmployedIncome()
                                      ? AppColors.primaryColor
                                      : AppColors.activeBorderColor,
                                  // AppColors.activeBorderColor,
                                ),
                                children: [],
                              ),
                            ),
                            // SvgIcon(assetPath: ImagePath.downIcon),
                          ],
                        ),
                        30.verticalSpace,
                        // InkWell(
                        //   borderRadius: BorderRadius.circular(24.r),
                        //   onTap: () {
                        //     ScaffoldMessenger.of(context).showSnackBar(
                        //       SnackBar(
                        //         content: const Text(
                        //           "This feature is under development",
                        //           style: TextStyle(color: Colors.white),
                        //         ),
                        //         backgroundColor: Colors.black, // you can change color
                        //         behavior: SnackBarBehavior.floating,
                        //         shape: RoundedRectangleBorder(
                        //           borderRadius: BorderRadius.circular(8.r),
                        //         ),
                        //         duration: const Duration(seconds: 2),
                        //       ),
                        //     );
                        //     // Handle document tap
                        //   },
                        //   child: Container(
                        //     height: 62.h,
                        //     padding: EdgeInsets.symmetric(horizontal: 8.w),
                        //     decoration: BoxDecoration(
                        //       border: Border.all(
                        //         color: AppColors.disableButtonColor,
                        //         width: 1.5.w,
                        //       ),
                        //       borderRadius: BorderRadius.circular(24.r),
                        //     ),
                        //     child: Row(
                        //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //       crossAxisAlignment: CrossAxisAlignment.center,
                        //       children: [
                        //         Row(
                        //           children: [
                        //             Text(
                        //               "Credit report",
                        //               style: AppTextStyleSU.regular18(
                        //                 AppColors.primaryText,
                        //               ),
                        //             ),
                        //           ],
                        //         ),
                        //         Row(
                        //           children: [
                        //             Text(
                        //               "Required",
                        //               style: AppTextStyleSU.regular12(
                        //                 AppColors.errorColor,
                        //               ).copyWith(fontStyle: FontStyle.italic),
                        //             ),
                        //             12.horizontalSpace,
                        //             Container(
                        //               padding: EdgeInsets.only(
                        //                 top: 5.h,
                        //                 bottom: 5.h,
                        //                 left: 10.w,
                        //                 right: 6.w,
                        //               ),
                        //               // padding: EdgeInsets.symmetric(
                        //               //   vertical: 5.h,
                        //               //   horizontal: 6.w,
                        //               // ),
                        //               decoration: BoxDecoration(
                        //                 color: AppColors.primaryColor,
                        //                 borderRadius: BorderRadius.circular(24.r),
                        //               ),
                        //               child: Row(
                        //                 children: [
                        //                   Text(
                        //                     "Order Report",
                        //                     style: AppTextStyleSU.semiBold14(
                        //                       AppColors.textWhiteColor,
                        //                     ),
                        //                   ),
                        //                   8.horizontalSpace,
                        //                   Container(
                        //                     width: 34.w,
                        //                     height: 30.h,
                        //                     decoration: BoxDecoration(
                        //                       color: AppColors.textWhiteColor,
                        //                       borderRadius: BorderRadius.circular(
                        //                         16.r,
                        //                       ),
                        //                       // shape: BoxShape.circle, // circular shape
                        //                     ),
                        //                     alignment: Alignment.center,
                        //                     // center text inside
                        //                     child: Padding(
                        //                       padding: EdgeInsets.all(4.w),
                        //                       child: Text(
                        //                         "\$19",
                        //                         style: AppTextStyleSU.semiBold14(
                        //                           AppColors.blackColor,
                        //                         ),
                        //                       ),
                        //                     ),
                        //                   ),
                        //                 ],
                        //               ),
                        //             ),
                        //           ],
                        //         ),
                        //       ],
                        //     ),
                        //   ),
                        // ),

                        // 16.verticalSpace,
                        DocRow(
                          iconHeight: 26.67.h,
                          iconWidth: 24.w,
                          assetPath: ImagePath.vehicleDocs,
                          currentStep: 0,
                          totalSteps: 1,
                          color:
                              _hasSelfEmployedIncome()
                                  ? AppColors.primaryColor
                                  : AppColors.activeBorderColor,
                          status: DocumentStatus.required,
                          showEditWhenFilled: false,
                          title:
                              AppLocalizations.of(
                                context,
                              ).documentsArticlesOfIncorporation,
                          onIconTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).documentsFeatureUnderDevelopment,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.black,
                                // you can change color
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          onTileTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).documentsFeatureUnderDevelopment,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.black,
                                // you can change color
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                        16.verticalSpace,
                        DocRow(
                          color:
                              _hasSelfEmployedIncome()
                                  ? AppColors.primaryColor
                                  : AppColors.activeBorderColor,
                          iconHeight: 26.67.h,
                          iconWidth: 24.w,
                          assetPath: ImagePath.hSTTaxNumber,
                          currentStep: 0,
                          totalSteps: 1,
                          status: DocumentStatus.required,
                          showEditWhenFilled: false,
                          title:
                              AppLocalizations.of(
                                context,
                              ).documentsHstTaxNumber,
                          onIconTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).documentsFeatureUnderDevelopment,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.black,
                                // you can change color
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          onTileTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).documentsFeatureUnderDevelopment,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.black,
                                // you can change color
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                        16.verticalSpace,
                        DocRow(
                          color:
                              _hasSelfEmployedIncome()
                                  ? AppColors.primaryColor
                                  : AppColors.activeBorderColor,
                          iconHeight: 30.h,
                          iconWidth: 30.w,
                          assetPath: ImagePath.financialStatements,
                          currentStep: 1,
                          totalSteps: 2,
                          status: DocumentStatus.required,
                          showEditWhenFilled: false,
                          title:
                              AppLocalizations.of(
                                context,
                              ).documentsFinancialStatements,
                          onIconTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).documentsFeatureUnderDevelopment,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.black,
                                // you can change color
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          onTileTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).documentsFeatureUnderDevelopment,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.black,
                                // you can change color
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                        16.verticalSpace,
                        DocRow(
                          color:
                              _hasSelfEmployedIncome()
                                  ? AppColors.primaryColor
                                  : AppColors.activeBorderColor,
                          iconHeight: 24.h,
                          iconWidth: 24.w,
                          assetPath: ImagePath.bankDetails,
                          currentStep: 1,
                          totalSteps: 3,
                          status: DocumentStatus.required,
                          showEditWhenFilled: false,
                          title:
                              AppLocalizations.of(
                                context,
                              ).documentsBankStatementsCorporate,
                          onIconTap: () {},
                          onTileTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).documentsFeatureUnderDevelopment,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.black,
                                // you can change color
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                        45.verticalSpace,
                        // Padding(
                        //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                        //   child: AppCommonButtonContainer(
                        //     height: 50.h,
                        //     onPressed: () {
                        //       Navigator.pop(context);
                        //       NavigationService.navigateTo(
                        //         AppRoutes.introductoryVideoView,
                        //       );
                        //     },
                        //     text: "Save & Next",
                        //     borderRadius: BorderRadius.circular(16.r),
                        //     backgroundColor: AppColors.primaryColor,
                        //     textColor: AppColors.textWhiteColor,
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // void _showCreditReportGeneratingDialog() {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder:
  //         (context) => Dialog(
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.circular(24.r),
  //           ),
  //           insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               Padding(
  //                 padding: EdgeInsets.only(
  //                   top: 20.h,
  //                   left: 29.5.w,
  //                   right: 29.5.w,
  //                   bottom: 24.h,
  //                 ),
  //                 child: RichText(
  //                   textAlign: TextAlign.center,
  //                   text: TextSpan(
  //                     text: "Generating ",
  //                     style: AppTextStyleSU.semiBold24(AppColors.primaryText),
  //                     children: [
  //                       TextSpan(
  //                         text: "Credit Report",
  //                         style: AppTextStyleSU.semiBold24(
  //                           AppColors.newPrimaryColor,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //               // 16.verticalSpace,
  //               Padding(
  //                 padding: EdgeInsets.symmetric(horizontal: 20.w),
  //                 child: Text(
  //                   "We're generating your credit report now. This may take a moment. You can continue using the app in the meantime.",
  //                   style: AppTextStyleSU.regular16(
  //                     AppColors.primaryColor,
  //                     textHeight: 22 / 16,
  //                   ),
  //                   textAlign: TextAlign.center,
  //                 ),
  //               ),
  //               24.verticalSpace,
  //               Image.asset(
  //                 "assets/temp_images/Credit Assessment Amico (1).png",
  //                 height: 220.h,
  //                 fit: BoxFit.contain,
  //               ),
  //               24.verticalSpace,
  //               Padding(
  //                 padding: EdgeInsets.symmetric(horizontal: 28.h),
  //                 child: RichText(
  //                   textAlign: TextAlign.center,
  //                   text: TextSpan(
  //                     text:
  //                         "Once it's ready, you'll be notified and can view it in ",
  //                     style: AppTextStyleSU.regular16(
  //                       AppColors.primaryColor,
  //                       textHeight: 22 / 16,
  //                     ),
  //                     children: [
  //                       TextSpan(
  //                         text: "Documents Vault.",
  //                         style: AppTextStyleSU.semiBold16(
  //                           AppColors.primaryText,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //               16.verticalSpace,
  //               TextButton(
  //                 onPressed: () {
  //                   Navigator.pop(context);
  //                   // NavigationService.navigateTo(
  //                   //   AppRoutes.creditReportDetailPage,
  //                   // );
  //                 },
  //                 child: Text(
  //                   "Done",
  //                   style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
  //                 ),
  //               ),
  //               8.verticalSpace,
  //             ],
  //           ),
  //         ),
  //   );
  // }

  List<OnboardingPageData> _documentsOnboardingPages() {
    const assetPath = 'assets/tutorial/documents_vault';
    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Your Secure ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Digital Safe',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'All your rental documents in one secure place. Everything is encrypted and easy to access.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Upload ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Documents',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Upload documents using your camera, photo library, or files. Clear steps to help guide you.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Choose How To ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Get Verify',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Select the document type you want to upload to get verified quickly and securely.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Simple Identity ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Verification',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Upload a government ID to confirm your identity and build trust with property owners.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'ID ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Verification',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Your ID is checked for accuracy, validity, and matching details to ensure everything is correct.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Built-In ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Credit Report',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'View your credit report instantly. Your score and details are securely pulled.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Proof Of ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(
                text: 'Income',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' Made Easy',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Verify your income once and reuse it for future rental applications with one click.',
        content: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
      ),
    ];
  }

  int _getGovernmentIdCount(DocumentsState state) {
    int count = 0;
    if (state.governmentIds?.canadianIdFront != null) count++;
    if (state.governmentIds?.canadianIdBack != null) count++;
    if (state.governmentIds?.secondaryIdFront != null) count++;
    if (state.governmentIds?.secondaryIdBack != null) count++;
    return count;
  }

  int _getPayStubsCount(DocumentsState state) {
    int count = 0;
    for (var doc in state.payStubsDocsList ?? []) {
      if (doc.payStubs1 != null) count++;
      if (doc.payStubs2 != null) count++;
      if (doc.payStubs3 != null) count++;
    }
    return count;
  }

  int _getVehicleDocsCount(DocumentsState state) {
    int count = 0;
    for (var doc in state.vehicleDocsList ?? []) {
      if (doc.vehicleDoc != null) count++;
    }
    return count;
  }

  int _getIncomeVerificationCount(DocumentsState state) {
    int count = 0;
    for (var doc in state.incomeVerificationList ?? []) {
      if (doc.incomeVerificationDoc != null) count++;
    }
    return count;
  }

  int _getBankStatementsCount(DocumentsState state) {
    int count = 0;
    for (var doc in state.bankStatementsList ?? []) {
      if (doc.bankStatementDoc != null) count++;
    }
    return count;
  }
}
