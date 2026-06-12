import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:photo_view/photo_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/document_capture/document_camera_view.dart';
import 'package:revun/app_pages/documents/pages/document_capture/document_capture_config.dart';
import 'package:revun/app_pages/my_stays/payment/bank_deposit/bank_deposit_payload.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class BankDepositDetailsScreen extends StatefulWidget {
  final double payableAmount;
  final String appBarTitle;

  const BankDepositDetailsScreen({
    super.key,
    required this.payableAmount,
    this.appBarTitle = 'Bank Deposit',
  });

  @override
  State<BankDepositDetailsScreen> createState() =>
      _BankDepositDetailsScreenState();
}

class _BankDepositDetailsScreenState extends State<BankDepositDetailsScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _refController = TextEditingController();
  final FocusNode _amountFocus = FocusNode();
  final FocusNode _refFocus = FocusNode();
  DateTime? _date;
  String? _receiptPath;
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    for (final f in [_amountFocus, _refFocus]) {
      f.addListener(_onFocusChanged);
    }
    _amountController.addListener(() => setState(() {}));
    _refController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final f in [_amountFocus, _refFocus]) {
      f.removeListener(_onFocusChanged);
      f.dispose();
    }
    _amountController.dispose();
    _refController.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    final v = _amountFocus.hasFocus || _refFocus.hasFocus;
    if (v != _isKeyboardVisible) setState(() => _isKeyboardVisible = v);
  }

  double get _amount {
    final cleaned = _amountController.text.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0;
  }

  bool get _canContinue =>
      _amount > 0 &&
      _date != null &&
      _refController.text.trim().isNotEmpty &&
      _receiptPath != null;

  Future<void> _pickDate() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.newPrimaryColor,
              onPrimary: AppColors.textWhiteColor,
              onSurface: AppColors.primaryText,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.newPrimaryColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    setState(() => _date = picked);
  }

  void _openReceiptPicker() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => DocumentCameraView(
              config: DocumentCaptureConfig.directDepositForm(
                DirectDepositForm(id: 0),
              ),
            ),
      ),
    );
    if (!mounted) return;
    // DocumentCameraView's flow uploads via DocumentsCubit and saves the
    // file path into state; read it back as the picked receipt path.
    final path =
        context
            .read<DocumentsCubit>()
            .state
            .directDepositForm
            ?.directDepositFormDoc;
    if (path != null && path.isNotEmpty) {
      setState(() => _receiptPath = path);
    }
  }

  void _onContinue() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(
      BankDepositPayload(
        amount: _amount,
        paymentDate: _date!,
        referenceId: _refController.text.trim(),
        receiptPath: _receiptPath!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasReceipt = _receiptPath != null;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: widget.appBarTitle),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
              children: [
                Text(
                  AppLocalizations.of(context).bankDepositPaymentDetails,
                  style: AppTextStyleSU.semiBold(
                    AppColors.primaryText,
                    24,
                  ).copyWith(height: 32 / 24, letterSpacing: -0.32),
                ),
                20.verticalSpace,
                _label(AppLocalizations.of(context).bankDepositAmount),
                8.verticalSpace,
                _amountField(),
                24.verticalSpace,
                _label(AppLocalizations.of(context).bankDepositPaymentDate),
                8.verticalSpace,
                _dateField(),
                24.verticalSpace,
                _label(AppLocalizations.of(context).bankDepositReferenceId),
                8.verticalSpace,
                _refField(),
                32.verticalSpace,
                hasReceipt ? _receiptPreview() : _receiptUploadCard(),
              ],
            ),
          ),
          _bottomArea(),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 4.w),
    child: Text(text, style: AppTextStyleSU.regular16(AppColors.secondaryText)),
  );

  Widget _amountField() {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        borderRadius: BorderRadius.circular(8.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Text(
            '\$',
            style: AppTextStyleSU.regular(
              _amountController.text.isEmpty
                  ? AppColors.textPlaceholder
                  : AppColors.subTextColor,
              18,
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: TextField(
              controller: _amountController,
              focusNode: _amountFocus,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                LengthLimitingTextInputFormatter(12),
              ],
              style: AppTextStyleSU.regular18(AppColors.primaryText),
              cursorColor: AppColors.primaryText,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateField() {
    return InkWell(
      onTap: _pickDate,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        height: 50.h,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
          borderRadius: BorderRadius.circular(8.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _date == null ? '' : DateFormat('dd/MM/yyyy').format(_date!),
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
            ),
            Icon(
              Icons.calendar_today_outlined,
              size: 20.w,
              color: AppColors.primaryText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _refField() {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        borderRadius: BorderRadius.circular(8.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: TextField(
        controller: _refController,
        focusNode: _refFocus,
        textCapitalization: TextCapitalization.characters,
        style: AppTextStyleSU.regular18(AppColors.primaryText),
        cursorColor: AppColors.primaryText,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          border: InputBorder.none,
          focusedBorder: InputBorder.none,
          isCollapsed: true,
          contentPadding: EdgeInsets.symmetric(vertical: 12.h),
        ),
      ),
    );
  }

  Widget _receiptUploadCard() {
    return InkWell(
      onTap: _openReceiptPicker,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        height: 204,
        padding: EdgeInsets.symmetric(horizontal: 36, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.dividerColor,
          border: Border.all(
            width: 1.5,
            color: AppColors.backButtonBorderColor,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).bankDepositBankReceipt,
              style: AppTextStyleSU.semiBold16(AppColors.primaryText),
            ),
            20.verticalSpace,
            Center(
              child: SvgPicture.string(
                '''<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M23.9993 28L29.3327 33.3333L41.3327 21.3333M53.3327 56V20.8C53.3327 16.3196 53.3327 14.0794 52.4607 12.3681C51.6937 10.8628 50.4699 9.63893 48.9646 8.87195C47.2533 8 45.0131 8 40.5327 8H23.466C18.9856 8 16.7454 8 15.0341 8.87195C13.5288 9.63893 12.305 10.8628 11.538 12.3681C10.666 14.0794 10.666 16.3196 10.666 20.8V56L17.9993 50.6667L24.666 56L31.9993 50.6667L39.3327 56L45.9994 50.6667L53.3327 56Z" stroke="#001D3D" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                width: 48.w,
                height: 48.w,
              ),
            ),
            16.verticalSpace,
            Center(
              child: Text(
                AppLocalizations.of(context).bankDepositUploadOrScanReceipt,
                style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              ),
            ),
            8.verticalSpace,
            Center(
              child: Text(
                AppLocalizations.of(context).bankDepositFileTypeHint,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _receiptPreview() {
    final path = _receiptPath!;
    final isPdf = path.toLowerCase().endsWith('.pdf');
    return GestureDetector(
      onTap: () {
        if (isPdf) return;
        showDialog(
          context: context,
          barrierColor: Colors.black87,
          builder:
              (_) => Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: EdgeInsets.zero,
                child: Stack(
                  children: [
                    PhotoView(
                      imageProvider: FileImage(File(path)),
                      backgroundDecoration: const BoxDecoration(
                        color: Colors.black,
                      ),
                    ),
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 8.h,
                      right: 8.w,
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 24.w,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        );
      },
      child: Container(
        constraints: BoxConstraints(minHeight: 180.h),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.fieldBorderColor),
          borderRadius: BorderRadius.circular(12.r),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            if (isPdf)
              SizedBox(
                height: 220.h,
                width: double.infinity,
                child: AbsorbPointer(
                  child: SfPdfViewer.file(
                    File(path),
                    canShowScrollHead: false,
                    canShowPaginationDialog: false,
                    enableDoubleTapZooming: false,
                  ),
                ),
              )
            else
              Image.file(
                File(path),
                fit: BoxFit.cover,
                width: double.infinity,
                height: 220.h,
              ),
            Positioned(
              top: 8.h,
              right: 8.w,
              child: InkWell(
                onTap: _openReceiptPicker,
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    size: 18.w,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomArea() {
    if (_isKeyboardVisible) {
      return KeyboardToolbar(
        focusNodes: [_amountFocus, _refFocus],
        onDone: () => FocusManager.instance.primaryFocus?.unfocus(),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      child: AppCommonButton(
        width: double.infinity,
        text: AppLocalizations.of(context).continueButton,
        isDisabled: !_canContinue,
        onPressed: _onContinue,
      ),
    );
  }
}
