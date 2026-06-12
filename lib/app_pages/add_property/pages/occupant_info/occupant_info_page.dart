import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/pages/utility_info/utility_info_new_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

enum OccupantType { tenant, owner }

class OccupantInfoPage extends StatefulWidget {
  const OccupantInfoPage({super.key});

  @override
  State<OccupantInfoPage> createState() => _OccupantInfoPageState();
}

class _OccupantInfoPageState extends State<OccupantInfoPage> {
  OccupantType? _selectedOccupantType;
  String? _selectedNoticePeriod;

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  final FocusNode _firstNameFocusNode = FocusNode();
  final FocusNode _lastNameFocusNode = FocusNode();
  final FocusNode _phoneFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        _firstNameFocusNode.hasFocus ||
        _lastNameFocusNode.hasFocus ||
        _phoneFocusNode.hasFocus ||
        _emailFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  final _formKey = GlobalKey<FormState>();

  // Notice period options
  final List<String> _noticePeriodOptions = [
    '1 hour',
    '3 hours',
    '6 hours',
    '12 hours',
    '24 hours',
    'No notice required',
  ];

  // Occupant type options
  final List<String> _occupantTypeOptions = ['Tenant', 'Owner'];

  @override
  void initState() {
    super.initState();
    _firstNameFocusNode.addListener(_updateKeyboardVisibility);
    _lastNameFocusNode.addListener(_updateKeyboardVisibility);
    _phoneFocusNode.addListener(_updateKeyboardVisibility);
    _emailFocusNode.addListener(_updateKeyboardVisibility);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _firstNameFocusNode.removeListener(_updateKeyboardVisibility);
    _lastNameFocusNode.removeListener(_updateKeyboardVisibility);
    _phoneFocusNode.removeListener(_updateKeyboardVisibility);
    _emailFocusNode.removeListener(_updateKeyboardVisibility);
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();
    _phoneFocusNode.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    if (_selectedOccupantType == null) return false;
    if (_selectedNoticePeriod == null) return false;

    if (_selectedOccupantType == OccupantType.tenant) {
      if (_firstNameController.text.isEmpty) return false;
      if (_lastNameController.text.isEmpty) return false;
      if (!_isValidPhone(_phoneController.text)) return false;
      if (!_isValidEmail(_emailController.text)) return false;
    }

    return true;
  }

  bool _isValidEmail(String email) {
    if (email.isEmpty) return false;
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  bool _isValidPhone(String phone) {
    if (phone.isEmpty) return false;
    // Canadian phone numbers: exactly 10 digits (area code + 7 digit number)
    // Remove formatting characters to count only digits
    final digitsOnly = phone.replaceAll(RegExp(r'[^0-9]'), '');
    return digitsOnly.length == 10;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).occupantInfoAppBarTitle,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          24.verticalSpace,
                          _buildTitle(),
                          24.verticalSpace,
                          // Occupant Type Dropdown
                          _buildDropdownField(
                            label:
                                AppLocalizations.of(
                                  context,
                                ).occupantInfoSelectOccupantType,
                            value:
                                _selectedOccupantType != null
                                    ? (_selectedOccupantType ==
                                            OccupantType.tenant
                                        ? 'Tenant'
                                        : 'Owner')
                                    : null,
                            options: _occupantTypeOptions,
                            onChanged: (value) {
                              setState(() {
                                _selectedOccupantType =
                                    value == 'Tenant'
                                        ? OccupantType.tenant
                                        : OccupantType.owner;
                              });
                            },
                          ),
                          24.verticalSpace,
                          // Notice Period Dropdown
                          _buildDropdownField(
                            label:
                                AppLocalizations.of(
                                  context,
                                ).occupantInfoSelectNoticePeriod,
                            value: _selectedNoticePeriod,
                            options: _noticePeriodOptions,
                            onChanged: (value) {
                              setState(() {
                                _selectedNoticePeriod = value;
                              });
                            },
                          ),
                          // Tenant-specific fields
                          if (_selectedOccupantType == OccupantType.tenant) ...[
                            24.verticalSpace,
                            // First Name & Last Name Row
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    label:
                                        AppLocalizations.of(
                                          context,
                                        ).occupantInfoTenantFirstName,
                                    controller: _firstNameController,
                                    focusNode: _firstNameFocusNode,
                                    textInputAction: TextInputAction.next,
                                    onFieldSubmitted:
                                        (_) => FocusScope.of(
                                          context,
                                        ).requestFocus(_lastNameFocusNode),
                                    hintText: "",
                                  ),
                                ),
                                15.horizontalSpace,
                                Expanded(
                                  child: _buildTextField(
                                    label:
                                        AppLocalizations.of(
                                          context,
                                        ).occupantInfoTenantLastName,
                                    controller: _lastNameController,
                                    focusNode: _lastNameFocusNode,
                                    textInputAction: TextInputAction.next,
                                    onFieldSubmitted:
                                        (_) => FocusScope.of(
                                          context,
                                        ).requestFocus(_phoneFocusNode),
                                    hintText: "",
                                  ),
                                ),
                              ],
                            ),
                            24.verticalSpace,
                            // Phone Number
                            _buildPhoneField(),
                            24.verticalSpace,
                            // Email
                            _buildTextField(
                              label: AppLocalizations.of(context).email,
                              controller: _emailController,
                              focusNode: _emailFocusNode,
                              textInputAction: TextInputAction.done,
                              hintText: "",
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value != null &&
                                    value.isNotEmpty &&
                                    !_isValidEmail(value)) {
                                  return AppLocalizations.of(
                                    context,
                                  ).occupantInfoInvalidEmail;
                                }
                                return null;
                              },
                            ),
                          ],
                          24.verticalSpace,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _buildBottomSection(),
            ],
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(
                focusNodes: [
                  _firstNameFocusNode,
                  _lastNameFocusNode,
                  _phoneFocusNode,
                  _emailFocusNode,
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.semiBold24(
          AppColors.primaryColor,
          textHeight: 24 / 24,
        ),
        children: [
          TextSpan(text: AppLocalizations.of(context).occupantInfoTitlePrefix),
          TextSpan(
            text: AppLocalizations.of(context).occupantInfoTitleHighlight,
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF2972F5),
              textHeight: 24 / 24,
            ),
          ),
          TextSpan(text: AppLocalizations.of(context).occupantInfoTitleSuffix),
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
          child: Text(
            label,
            style: AppTextStyleSU.regular16(
              const Color(0xFF727B8C),
              textHeight: 16 / 16,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton2<String>(
              isExpanded: true,
              hint: Padding(
                padding: EdgeInsets.only(left: 8.w),
                child: Text(
                  AppLocalizations.of(context).occupantInfoSelectHint,
                  style: AppTextStyleSU.regular16(
                    const Color(0xFF9AA2B0),
                    textHeight: 16 / 16,
                  ),
                ),
              ),
              value: value,
              items:
                  options.map((String option) {
                    return DropdownMenuItem<String>(
                      value: option,
                      child: Text(
                        option,
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryColor,
                          textHeight: 16 / 16,
                        ),
                      ),
                    );
                  }).toList(),
              onChanged: onChanged,
              selectedItemBuilder: (context) {
                return options.map((item) {
                  return Padding(
                    padding: EdgeInsets.only(left: 8.w),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        item,
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryColor,
                          textHeight: 16 / 16,
                        ),
                      ),
                    ),
                  );
                }).toList();
              },
              buttonStyleData: ButtonStyleData(
                height: 50.h,
                padding: EdgeInsets.only(right: 12.w),
              ),
              iconStyleData: IconStyleData(
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.primaryColor,
                ),
                iconSize: 24.sp,
              ),
              dropdownStyleData: DropdownStyleData(
                maxHeight: 200.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                elevation: 0,
              ),
              menuItemStyleData: MenuItemStyleData(
                height: 48.h,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    FocusNode? focusNode,
    TextInputAction? textInputAction,
    Function(String)? onFieldSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
          child: Text(
            label,
            style: AppTextStyleSU.regular16(
              const Color(0xFF727B8C),
              textHeight: 16 / 16,
            ),
          ),
        ),
        Container(
          height: 50.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
          ),
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            textInputAction: textInputAction,
            onFieldSubmitted: onFieldSubmitted,
            keyboardType: keyboardType,
            style: AppTextStyleSU.regular18(AppColors.primaryColor),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTextStyleSU.regular18(const Color(0xFF9AA2B0)),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              // No focus border per Figma
              enabledBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 12.h,
              ),
            ),
            validator: validator,
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
          child: Text(
            AppLocalizations.of(context).occupantInfoPhoneNumber,
            style: AppTextStyleSU.regular16(
              const Color(0xFF727B8C),
              textHeight: 16 / 16,
            ),
          ),
        ),
        Container(
          height: 50.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
          ),
          child: Row(
            children: [
              // Country code section
              Padding(
                padding: EdgeInsets.only(left: 16.w),
                child: Row(
                  children: [
                    // Canada flag emoji
                    Text("🇨🇦", style: TextStyle(fontSize: 20.sp)),
                    5.horizontalSpace,
                    Text(
                      "+1",
                      style: AppTextStyleSU.regular18(AppColors.primaryColor),
                    ),
                  ],
                ),
              ),
              12.horizontalSpace,
              // Phone input
              Expanded(
                child: TextFormField(
                  controller: _phoneController,
                  focusNode: _phoneFocusNode,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted:
                      (_) =>
                          FocusScope.of(context).requestFocus(_emailFocusNode),
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    _PhoneNumberFormatter(),
                    // Filters digits and formats as (XXX) XXX-XXXX
                  ],
                  style: AppTextStyleSU.regular18(AppColors.primaryColor),
                  decoration: InputDecoration(
                    hintText: "(XXX) XXX-XXXX",
                    hintStyle: AppTextStyleSU.regular18(
                      const Color(0xFF9AA2B0),
                    ),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    // No focus border per Figma
                    enabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSection() {
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          12.verticalSpace,
          // Save Button
          AppCommonButtonContainer(
            text: AppLocalizations.of(context).save,
            height: 50.h,
            onPressed: () async {
              if (_isFormValid) {
                final success = await context
                    .read<AddPropertyCubit>()
                    .saveOccupantDetails(
                      occupancyStatus: "Occupied",
                      // Implied since we are on this page
                      whoOccupied:
                          _selectedOccupantType == OccupantType.owner
                              ? "OWNER"
                              : "TENANT",
                      noticePeriod: _selectedNoticePeriod!,
                      tenantFirstName:
                          _selectedOccupantType == OccupantType.tenant
                              ? _firstNameController.text
                              : null,
                      tenantLastName:
                          _selectedOccupantType == OccupantType.tenant
                              ? _lastNameController.text
                              : null,
                      tenantPhone:
                          _selectedOccupantType == OccupantType.tenant
                              ? _phoneController.text
                              : null,
                      tenantEmail:
                          _selectedOccupantType == OccupantType.tenant
                              ? _emailController.text
                              : null,
                    );

                if (success && mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UtilityInfoNewPage(),
                    ),
                  );
                }
              }
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor:
                _isFormValid ? AppColors.primaryColor : const Color(0xFFE5E7EB),
            textColor: _isFormValid ? Colors.white : const Color(0xFF9AA2B0),
          ),
          12.verticalSpace,
          // Progress Bar
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // CSS: First segment full + second half active (1.5 segments)
    return Row(
      children: List.generate(6, (index) {
        return Expanded(
          child:
              index == 1
                  // Second segment - half filled
                  ? Container(
                    height: 4.h,
                    margin: EdgeInsets.only(right: 5.w),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(4.75.r),
                                bottomLeft: Radius.circular(4.75.r),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5E7EB),
                              borderRadius: BorderRadius.only(
                                topRight: Radius.circular(4.75.r),
                                bottomRight: Radius.circular(4.75.r),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                  // Other segments - full color
                  : Container(
                    height: 4.h,
                    margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
                    decoration: BoxDecoration(
                      color:
                          index == 0
                              ? AppColors.primaryColor
                              : const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(4.75.r),
                    ),
                  ),
        );
      }),
    );
  }
}

// Custom formatter for phone number (XXX) XXX-XXXX
class _PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Extract only digits from input
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    // Limit to 10 digits (Canadian phone number)
    final limitedDigits =
        digitsOnly.length > 10 ? digitsOnly.substring(0, 10) : digitsOnly;

    if (limitedDigits.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final buffer = StringBuffer();
    for (int i = 0; i < limitedDigits.length; i++) {
      if (i == 0) buffer.write('(');
      buffer.write(limitedDigits[i]);
      if (i == 2 && limitedDigits.length > 3) buffer.write(') ');
      if (i == 5 && limitedDigits.length > 6) buffer.write('-');
    }

    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}
