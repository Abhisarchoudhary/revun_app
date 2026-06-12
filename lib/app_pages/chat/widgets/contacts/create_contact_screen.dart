import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/chat/cubit/create_contact/create_contact_cubit.dart';
import 'package:revun/app_pages/chat/cubit/create_contact/create_contact_state.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart' as constants;
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class CreateContactScreen extends StatelessWidget {
  const CreateContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreateContactCubit(),
      child: const _CreateContactBody(),
    );
  }
}

class _CreateContactBody extends StatefulWidget {
  const _CreateContactBody();

  @override
  State<_CreateContactBody> createState() => _CreateContactBodyState();
}

class _CreateContactBodyState extends State<_CreateContactBody> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final FocusNode _firstNameFocus = FocusNode();
  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  bool _isKeyboardVisible = false;

  final _phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    _firstNameFocus.addListener(_updateKeyboardVisibility);
    _lastNameFocus.addListener(_updateKeyboardVisibility);
    _phoneFocus.addListener(_updateKeyboardVisibility);
  }

  void _updateKeyboardVisibility() {
    final hasFocus =
        _firstNameFocus.hasFocus ||
        _lastNameFocus.hasFocus ||
        _phoneFocus.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _firstNameFocus.removeListener(_updateKeyboardVisibility);
    _lastNameFocus.removeListener(_updateKeyboardVisibility);
    _phoneFocus.removeListener(_updateKeyboardVisibility);
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  void _handleAddContact() async {
    final cubit = context.read<CreateContactCubit>();
    if (!cubit.state.isFormValid) return;

    await cubit.addContact();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).chatNewContact,
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Handle more options
            },
            icon: const Icon(
              Icons.more_vert,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
      body: BlocBuilder<CreateContactCubit, CreateContactState>(
        builder: (context, state) {
          return Stack(
            children: [
              SafeArea(
                top: false,
                child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  children: [
                    20.verticalSpace,
                    MyAccountTextField(
                      controller: _firstNameController,
                      focusNode: _firstNameFocus,
                      labelText: AppLocalizations.of(context).chatFirstName,
                      labelTextSize: 16.sp,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      onSubmitted: (_) {
                        FocusScope.of(context).requestFocus(_lastNameFocus);
                      },
                      onChanged: (value) {
                        context
                            .read<CreateContactCubit>()
                            .onFirstNameChanged(value);
                      },
                    ),
                    16.verticalSpace,
                    MyAccountTextField(
                      controller: _lastNameController,
                      focusNode: _lastNameFocus,
                      labelText: AppLocalizations.of(context).chatLastName,
                      labelTextSize: 16.sp,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      onSubmitted: (_) {
                        FocusScope.of(context).requestFocus(_phoneFocus);
                      },
                      onChanged: (value) {
                        context
                            .read<CreateContactCubit>()
                            .onLastNameChanged(value);
                      },
                    ),
                    24.verticalSpace,
                    Text(
                      AppLocalizations.of(context).chatPhoneNumber,
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                    ),
                    4.verticalSpace,
                    _buildPhoneField(state),
                    24.verticalSpace,
                    _buildSyncToggle(state),
                    32.verticalSpace,
                    _buildQrCodeButton(),
                  ],
                ),
              ),
              _buildAddContactButton(state),
              24.verticalSpace,
            ],
                ),
              ),
              if (_isKeyboardVisible)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  child: KeyboardToolbar(
                    focusNodes: [_firstNameFocus, _lastNameFocus, _phoneFocus],
                    onDone: _handleAddContact,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPhoneField(CreateContactState state) {
    return IntlPhoneField(
      pickerDialogStyle: PickerDialogStyle(
        backgroundColor: AppColors.textWhiteColor,
        countryCodeStyle: AppTextStyleSU.regular16(AppColors.primaryText),
        countryNameStyle: AppTextStyleSU.regular16(AppColors.primaryText),
        listTileDivider: Container(),
        listTilePadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        searchFieldCursorColor: AppColors.primaryColor,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        searchFieldInputDecoration: InputDecoration(
          border: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.fieldBorderColor),
          ),
          hintText: AppLocalizations.of(context).search,
          hintStyle: AppTextStyleSU.regular18(
            AppColors.primaryText.withOpacity(.3),
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16.0, bottom: 2),
            child: SvgIcon(
              assetPath: ImagePath.searchGreyIcon,
              height: 16.h,
              width: 16.w,
            ),
          ),
          prefixIconConstraints: BoxConstraints(maxWidth: 42, minWidth: 38),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.fieldBorderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.fieldBorderColor),
          ),
        ),
      ),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: _phoneController,
      focusNode: _phoneFocus,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _handleAddContact(),
      inputFormatters: [_phoneMaskFormatter],
      disableLengthCheck: true,
      showDropdownIcon: false,
      flagsButtonPadding: EdgeInsets.only(left: 8.w),
      dropdownTextStyle: AppTextStyleSU.regular18(AppColors.primaryText),
      dropdownDecoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      onCountryChanged: (country) {
        final rawNumber = _phoneMaskFormatter.getUnmaskedText();
        final isValid = constants.isValidPhoneNumber(rawNumber);
        final isTenDigits = rawNumber.length == 10;

        if (rawNumber.isEmpty) {
          _phoneController.clear();
        }

        context.read<CreateContactCubit>().onPhoneChanged(
              countryCode: '+${country.dialCode}',
              number: _phoneController.text,
              isValid: isTenDigits && isValid,
              error: isTenDigits && !isValid
                  ? AppLocalizations.of(context).chatInvalidMobileNumber
                  : null,
            );
      },
      initialCountryCode: 'CA',
      onChanged: (phone) {
        final rawNumber = _phoneMaskFormatter.getUnmaskedText();
        final isValid = constants.isValidPhoneNumber(rawNumber);
        final isTenDigits = rawNumber.length == 10;

        if (rawNumber.isEmpty) {
          _phoneController.clear();
        }

        context.read<CreateContactCubit>().onPhoneChanged(
              countryCode: phone.countryCode,
              number: phone.number,
              isValid: isTenDigits && isValid,
              error: isTenDigits && !isValid
                  ? AppLocalizations.of(context).chatInvalidMobileNumber
                  : null,
            );
      },
      decoration: InputDecoration(
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.red.shade400, width: 1),
        ),
        hintText: AppLocalizations.of(context).chatPhoneNumberHint,
        hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12.w,
          vertical: 16.h,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: AppColors.fieldBorderColor,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: AppColors.backButtonBorderColor,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: AppColors.lightText,
            width: 1.5,
          ),
        ),
      ),
      style: AppTextStyleSU.regular18(AppColors.primaryText),
      validator: (value) {
        if (value?.number.isEmpty == true) {
          return AppLocalizations.of(context).chatPleaseEnterPhoneNumber;
        }
        return null;
      },
    );
  }

  Widget _buildSyncToggle(CreateContactState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          AppLocalizations.of(context).chatSyncContactToPhone,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
        Switch.adaptive(
          value: state.syncToPhone,
          activeColor: Colors.white,
          activeTrackColor: AppColors.primaryColor,
          onChanged: (value) {
            context.read<CreateContactCubit>().onSyncToPhoneChanged(value);
          },
        ),
      ],
    );
  }

  Widget _buildQrCodeButton() {
    return GestureDetector(
      onTap: () {
        context.read<CreateContactCubit>().addViaQrCode();
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.qr_code_scanner,
            size: 24.r,
            color: AppColors.primaryText,
          ),
          12.horizontalSpace,
          Text(
            AppLocalizations.of(context).chatAddViaQrCode,
            style: AppTextStyleSU.medium16(AppColors.primaryText),
          ),
        ],
      ),
    );
  }

  Widget _buildAddContactButton(CreateContactState state) {
    final isValid = state.isFormValid;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: AppCommonButtonContainer(
        height: 50.h,
        text: '',
        borderRadius: BorderRadius.circular(16.r),
        backgroundColor:
            isValid ? AppColors.primaryColor : AppColors.disableButtonColor,
        borderColor:
            isValid ? AppColors.primaryColor : AppColors.disableButtonColor,
        onPressed: isValid ? _handleAddContact : () {},
        child: state.isLoading
            ? const LoadingIndicator()
            : Text(
                AppLocalizations.of(context).chatAddContact,
                style: AppTextStyleSU.semiBold18(
                  isValid
                      ? AppColors.textWhiteColor
                      : AppColors.disableButtonTextColor,
                ),
              ),
      ),
    );
  }
}
