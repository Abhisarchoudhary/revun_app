import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/direct_deposit_from/direct_deposit_form_page.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class BankDetailsScreen extends StatefulWidget {
  const BankDetailsScreen({super.key});

  @override
  State<BankDetailsScreen> createState() => _BankDetailsScreenState();
}

class _BankDetailsScreenState extends State<BankDetailsScreen> {
  static const List<_Bank> _banks = [
    _Bank(name: 'Scotiabank', institutionNumber: '001'),
    _Bank(name: 'Royal Bank of Canada', institutionNumber: '003'),
    _Bank(name: 'TD Canada Trust', institutionNumber: '004'),
    _Bank(name: 'Bank of Montreal', institutionNumber: '002'),
    _Bank(name: 'CIBC', institutionNumber: '010'),
    _Bank(name: 'HSBC Canada', institutionNumber: '016'),
  ];

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _transitController = TextEditingController();
  final TextEditingController _accountController = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _transitFocus = FocusNode();
  final FocusNode _accountFocus = FocusNode();

  _Bank? _selectedBank;
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    for (final n in [_nameFocus, _transitFocus, _accountFocus]) {
      n.addListener(_onFocusChanged);
    }
    for (final c in [_nameController, _transitController, _accountController]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final n in [_nameFocus, _transitFocus, _accountFocus]) {
      n.removeListener(_onFocusChanged);
      n.dispose();
    }
    _nameController.dispose();
    _transitController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    final visible = [
      _nameFocus,
      _transitFocus,
      _accountFocus,
    ].any((n) => n.hasFocus);
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  bool _hasPdf(DocumentsState state) {
    final url = state.directDepositForm?.directDepositFormDoc;
    return url != null && url.isNotEmpty;
  }

  bool _canSave(DocumentsState state) {
    return _nameController.text.trim().isNotEmpty &&
        _selectedBank != null &&
        _transitController.text.replaceAll(' ', '').length == 5 &&
        _accountController.text.replaceAll(' ', '').length >= 7 &&
        _hasPdf(state);
  }

  void _onSave() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  Future<void> _openDdfPage() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'withdraw_flow'),
        builder: (_) => const DirectDepositFormPage(),
      ),
    );
    if (mounted) setState(() {});
  }

  void _pickBank() {
    FocusManager.instance.primaryFocus?.unfocus();
    showModalBottomSheet<_Bank>(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder:
          (sheetContext) => SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40.w,
                    height: 4.h,
                    margin: EdgeInsets.only(bottom: 12.h),
                    decoration: BoxDecoration(
                      color: AppColors.fieldBorderColor,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      AppLocalizations.of(sheetContext).bankDetailsSelectBank,
                      style: AppTextStyleSU.semiBold(AppColors.primaryText, 18),
                    ),
                  ),
                  12.verticalSpace,
                  ..._banks.map(
                    (b) => InkWell(
                      onTap: () => Navigator.of(sheetContext).pop(b),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 14.h,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                b.name,
                                style: AppTextStyleSU.regular(
                                  AppColors.primaryText,
                                  16,
                                ),
                              ),
                            ),
                            if (_selectedBank?.name == b.name)
                              Icon(
                                Icons.check,
                                size: 18.w,
                                color: AppColors.newPrimaryColor,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    ).then((b) {
      if (b != null) setState(() => _selectedBank = b);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DocumentsCubit, DocumentsState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: CommonAppbar(
            title: AppLocalizations.of(context).bankDetailsTitle,
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                  children: [
                    _label(
                      AppLocalizations.of(context).bankDetailsAccountHolderName,
                    ),
                    4.verticalSpace,
                    _textField(
                      controller: _nameController,
                      focusNode: _nameFocus,
                      hint:
                          AppLocalizations.of(
                            context,
                          ).bankDetailsAccountHolderNameHint,
                      muted: true,
                    ),
                    24.verticalSpace,
                    _label(AppLocalizations.of(context).bankDetailsBankName),
                    4.verticalSpace,
                    _bankDropdown(),
                    24.verticalSpace,
                    _label(
                      AppLocalizations.of(context).bankDetailsInstitutionNumber,
                    ),
                    4.verticalSpace,
                    _readOnlyField(
                      _selectedBank?.institutionNumber ?? '',
                      hint:
                          AppLocalizations.of(
                            context,
                          ).bankDetailsInstitutionNumberHint,
                    ),
                    24.verticalSpace,
                    _label(
                      AppLocalizations.of(context).bankDetailsTransitNumber,
                    ),
                    4.verticalSpace,
                    _textField(
                      controller: _transitController,
                      focusNode: _transitFocus,
                      hint:
                          AppLocalizations.of(
                            context,
                          ).bankDetailsTransitNumberHint,
                      keyboardType: TextInputType.number,
                      formatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(5),
                      ],
                    ),
                    24.verticalSpace,
                    _label(
                      AppLocalizations.of(context).bankDetailsAccountNumber,
                    ),
                    4.verticalSpace,
                    _textField(
                      controller: _accountController,
                      focusNode: _accountFocus,
                      hint:
                          AppLocalizations.of(
                            context,
                          ).bankDetailsAccountNumberHint,
                      keyboardType: TextInputType.number,
                      formatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(15),
                      ],
                    ),
                    24.verticalSpace,
                    _directDepositFormRow(_hasPdf(state)),
                  ],
                ),
              ),
              _bottomArea(state),
            ],
          ),
        );
      },
    );
  }

  Widget _label(String text) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 4.w),
    child: Text(text, style: AppTextStyleSU.regular16(AppColors.secondaryText)),
  );

  Widget _textField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hint,
    bool muted = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? formatters,
  }) {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color:
            muted && controller.text.isEmpty
                ? AppColors.backButtonBGColor
                : Colors.white,
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        borderRadius: BorderRadius.circular(8.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        inputFormatters: formatters,
        style: AppTextStyleSU.regular18(AppColors.primaryText),
        cursorColor: AppColors.primaryText,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyleSU.regular18(AppColors.textPlaceholder),
          border: InputBorder.none,
          focusedBorder: InputBorder.none,
          isCollapsed: true,
          contentPadding: EdgeInsets.symmetric(vertical: 12.h),
        ),
      ),
    );
  }

  Widget _readOnlyField(String value, {required String hint}) {
    final isEmpty = value.isEmpty;
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color: isEmpty ? AppColors.backButtonBGColor : Colors.white,
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        borderRadius: BorderRadius.circular(8.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      alignment: Alignment.centerLeft,
      child: Text(
        isEmpty ? hint : value,
        style: AppTextStyleSU.regular18(
          isEmpty ? AppColors.textPlaceholder : AppColors.primaryText,
        ),
      ),
    );
  }

  Widget _bankDropdown() {
    return InkWell(
      onTap: _pickBank,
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
                _selectedBank?.name ??
                    AppLocalizations.of(context).bankDetailsSelectBank,
                style: AppTextStyleSU.regular18(
                  _selectedBank == null
                      ? AppColors.textPlaceholder
                      : AppColors.primaryText,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: AppColors.primaryText,
              size: 24.w,
            ),
          ],
        ),
      ),
    );
  }

  Widget _directDepositFormRow(bool hasDdf) {
    return InkWell(
      onTap: _openDdfPage,
      borderRadius: BorderRadius.circular(24.r),
      child: Container(
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            SvgPicture.string(
              '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16 2.667L4 8.667h24l-12-6Z" stroke="#001D3D" stroke-width="1.5" stroke-linejoin="round"/>
<path d="M6 14v10M11.333 14v10M16 14v10M20.667 14v10M26 14v10M3 24h26M3 28h26" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round"/>
</svg>
''',
              width: 32.w,
              height: 32.w,
            ),
            12.horizontalSpace,
            Expanded(
              child: Text(
                AppLocalizations.of(context).bankDetailsDirectDepositForm,
                style: AppTextStyleSU.regular(AppColors.primaryText, 18),
              ),
            ),
            if (hasDdf)
              SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12 22C17.523 22 22 17.523 22 12C22 6.477 17.523 2 12 2C6.477 2 2 6.477 2 12C2 17.523 6.477 22 12 22Z" stroke="#176FEB" stroke-width="1.5"/>
<path d="M8.5 12.5L10.5 14.5L15.5 9.5" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                width: 24.w,
                height: 24.w,
              )
            else
              Icon(
                Icons.chevron_right,
                color: AppColors.primaryText,
                size: 24.w,
              ),
          ],
        ),
      ),
    );
  }

  Widget _bottomArea(DocumentsState state) {
    if (_isKeyboardVisible) {
      return KeyboardToolbar(
        focusNodes: [_nameFocus, _transitFocus, _accountFocus],
        onDone: () => FocusManager.instance.primaryFocus?.unfocus(),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      child: AppCommonButton(
        width: double.infinity,
        text: AppLocalizations.of(context).save,
        isDisabled: !_canSave(state),
        onPressed: _onSave,
      ),
    );
  }
}

class _Bank {
  final String name;
  final String institutionNumber;

  const _Bank({required this.name, required this.institutionNumber});
}
