import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:rypm_app/app_pages/add_property/pages/company_details/company_location_page.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class CompanyDetailsPage extends StatefulWidget {
  const CompanyDetailsPage({super.key});

  @override
  State<CompanyDetailsPage> createState() => _CompanyDetailsPageState();
}

class _CompanyDetailsPageState extends State<CompanyDetailsPage> {
  late TextEditingController _companyNameController;
  late TextEditingController _corporationNumberController;
  late TextEditingController _taxIdController;
  late TextEditingController _websiteController;
  String? _phoneNumber;

  final maskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  @override
  void initState() {
    super.initState();
    final state = context.read<AddPropertyCubit>().state.companyDetailsState;
    _companyNameController = TextEditingController(text: state?.companyName);
    _corporationNumberController = TextEditingController(
      text: state?.corporationNumber,
    );
    _taxIdController = TextEditingController(text: state?.taxId);
    _websiteController = TextEditingController(text: state?.website);
    _phoneNumber = state?.companyPhoneNumber;
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _corporationNumberController.dispose();
    _taxIdController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  bool get _isValid {
    return _companyNameController.text.isNotEmpty &&
        _corporationNumberController.text.isNotEmpty &&
        _taxIdController.text.isNotEmpty &&
        maskFormatter.getUnmaskedText().length == 10;
  }

  void _updateState() {
    context.read<AddPropertyCubit>().updateCompanyDetails(
      companyName: _companyNameController.text,
      corporationNumber: _corporationNumberController.text,
      taxId: _taxIdController.text,
      companyPhoneNumber: _phoneNumber,
      website: _websiteController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: "Company detail",
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  _buildLabel("Company Name"),
                  8.verticalSpace,
                  _buildTextField(
                    controller: _companyNameController,
                    hintText: "",
                    onChanged: (_) => setState(() => _updateState()),
                  ),
                  16.verticalSpace,
                  _buildLabel("Corporation Number"),
                  8.verticalSpace,
                  _buildTextField(
                    controller: _corporationNumberController,
                    hintText: "",
                    keyboardType: TextInputType.visiblePassword,
                    onChanged: (_) => setState(() => _updateState()),
                  ),
                  16.verticalSpace,
                  _buildLabel("Tax ID"),
                  8.verticalSpace,
                  _buildTextField(
                    controller: _taxIdController,
                    hintText: "",
                    keyboardType: TextInputType.visiblePassword,
                    onChanged: (_) => setState(() => _updateState()),
                  ),
                  16.verticalSpace,
                  _buildLabel("Company phone number"),
                  8.verticalSpace,
                  _buildPhoneField(),
                  16.verticalSpace,
                  _buildLabel("Website"),
                  8.verticalSpace,
                  _buildTextField(
                    controller: _websiteController,
                    hintText: "Enter link",
                    suffixIcon: Icon(
                      Icons.link,
                      color: Color(0xFF6A7282),
                      size: 20.sp,
                    ),
                    onChanged: (_) => setState(() => _updateState()),
                  ),
                  24.verticalSpace,
                ],
              ),
            ),
          ),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: AppTextStyleSU.regular16(
        const Color(0xFF727B8C),
        textHeight: 16 / 16,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    Widget? suffixIcon,
    Function(String)? onChanged,
    TextInputType? keyboardType,
  }) {
    // Using Container for height constraint but moving decoration to TextField
    return SizedBox(
      height: 50.h,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: AppTextStyleSU.regular16(
          AppColors.primaryColor,
          textHeight: 16 / 16,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTextStyleSU.regular16(
            const Color(0xFF9AA2B0),
            textHeight: 16 / 16,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 15.h,
          ),
          suffixIcon: suffixIcon,
          // Borders
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildPhoneField() {
    return IntlPhoneField(
      initialCountryCode: 'CA',
      disableLengthCheck: true,
      flagsButtonPadding: EdgeInsets.only(left: 10.w),
      dropdownIconPosition: IconPosition.trailing,
      dropdownIcon: Icon(Icons.arrow_drop_down, color: const Color(0xFF9AA2B0)),
      showCountryFlag: true,
      style: AppTextStyleSU.regular16(
        AppColors.primaryColor,
        textHeight: 16 / 16,
      ),
      inputFormatters: [maskFormatter],
      decoration: InputDecoration(
        hintText: "(XXX) XXX - XXXX",
        hintStyle: AppTextStyleSU.regular16(
          const Color(0xFF9AA2B0),
          textHeight: 16 / 16,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
        fillColor: Colors.white,
        filled: true,
        // Borders
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.5),
        ),
      ),
      onChanged: (phone) {
        setState(() {
          _phoneNumber = phone.completeNumber;
          _updateState();
        });
      },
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
          // Next Button
          AppCommonButtonContainer(
            text: "Next",
            height: 50.h,
            onPressed: () {
              if (_isValid) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CompanyLocationPage(),
                  ),
                );
              }
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor:
                _isValid ? AppColors.primaryColor : const Color(0xFFE5E7EB),
            textColor: _isValid ? Colors.white : const Color(0xFF9AA2B0),
          ),
        ],
      ),
    );
  }
}
