import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_dialog_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/my_stays/invite_occupant_request.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

import '../cubit/occupants_cubit.dart';
import 'add_tenants/personal_information_adults.dart';

class InviteOccupantInfoView extends StatefulWidget {
  /// The reserve the invited occupant will be linked to (sent as
  /// `tenant_stay_id` when the occupant account is created downstream).
  final String? tenantStayId;

  const InviteOccupantInfoView({super.key, this.tenantStayId});

  @override
  State<InviteOccupantInfoView> createState() => _InviteOccupantInfoViewState();
}

class _InviteOccupantInfoViewState extends State<InviteOccupantInfoView> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();

  final FocusNode _firstNameFocus = FocusNode();
  final FocusNode _lastNameFocus = FocusNode();

  RelationshipType? _relationship;
  DateTime? _dateOfBirth;
  String? _incomeSource;

  bool get _isUnder18 {
    if (_dateOfBirth == null) return false;
    return _calculateAge(_dateOfBirth!) < 18;
  }

  bool get _isFormValid {
    final hasName =
        _firstNameController.text.trim().isNotEmpty &&
        _lastNameController.text.trim().isNotEmpty;
    final hasRelationship = _relationship != null;
    final hasDob = _dateOfBirth != null;

    if (!hasName || !hasRelationship || !hasDob) return false;

    if (_isUnder18) return true;

    return _incomeSource != null;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).inviteTenantPersonalInformation,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  children: [
                    20.verticalSpace,
                    // First name
                    MyAccountTextField(
                      controller: _firstNameController,
                      focusNode: _firstNameFocus,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => _lastNameFocus.requestFocus(),
                      labelText: AppLocalizations.of(context).inviteTenantFirstName,
                      labelTextSize: 16.sp,
                      hasError: false,
                      onChanged: (_) => setState(() {}),
                    ),
                    12.verticalSpace,
                    // Last name
                    MyAccountTextField(
                      controller: _lastNameController,
                      focusNode: _lastNameFocus,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => FocusScope.of(context).unfocus(),
                      labelText: AppLocalizations.of(context).inviteTenantLastName,
                      labelTextSize: 16.sp,
                      hasError: false,
                      onChanged: (_) => setState(() {}),
                    ),
                    24.verticalSpace,
                    // Relationship
                    Text(
                      AppLocalizations.of(context).inviteTenantRelationship,
                      style: AppTextStyleSU.regular16(AppColors.secondaryText),
                    ),
                    4.verticalSpace,
                    _buildRelationshipDropdown(),
                    24.verticalSpace,
                    // Date of birth
                    Text(
                      AppLocalizations.of(context).inviteTenantDateOfBirth,
                      style: AppTextStyleSU.regular16(AppColors.secondaryText),
                    ),
                    4.verticalSpace,
                    _buildDateOfBirthField(),

                    // Income question (only if 18+)
                    if (_dateOfBirth != null && !_isUnder18) ...[
                      24.verticalSpace,
                      Text(
                        AppLocalizations.of(
                          context,
                        ).inviteTenantOccupantIncomeQuestion,
                        style: AppTextStyleSU.regular16(
                          AppColors.secondaryText,
                        ),
                      ),
                      4.verticalSpace,
                      _buildIncomeDropdown(),
                      8.verticalSpace,
                      Text(
                        AppLocalizations.of(
                          context,
                        ).inviteTenantIncomeSourceHelp,
                        style: AppTextStyleSU.regular16(
                          AppColors.subTextColor,
                          textHeight: 20 / 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Keyboard toolbar or bottom CTA
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
                child: AppCommonButton(
                  isDisabled: !_isFormValid || _isSaving,
                  text: AppLocalizations.of(context).continueButton,
                  backgroundColor: AppColors.newPrimaryColor,
                  onPressed: () async {
                    final occupant = _buildOccupantResult();

                    if (_isUnder18) {
                      final tenantStayId = widget.tenantStayId;
                      if (tenantStayId == null) {
                        Navigator.pop(context, occupant);
                        return;
                      }

                      AppDialogLoader.show();
                      final dob = _dateOfBirth!;
                      final dobStr =
                          '${dob.year}-${dob.month.toString().padLeft(2, '0')}-${dob.day.toString().padLeft(2, '0')}';
                      final leadTenantId =
                          context.read<AuthCubit>().state.userData?.id;

                      final response = await MyStaysService.inviteOccupant(
                        InviteOccupantRequest(
                          firstName: _firstNameController.text.trim(),
                          lastName: _lastNameController.text.trim(),
                          relationship: _relationship!.label,
                          dateOfBirth: dobStr,
                          hasSourceOfIncome: false,
                          tenantStayId: tenantStayId,
                          leadTenantId: leadTenantId,
                        ),
                      );
                      await AppDialogLoader.hide();

                      final isSuccess = response != null &&
                          (response['success'] == true ||
                              response['status'] == true);
                      if (isSuccess && mounted) {
                        Navigator.pop(context, occupant);
                      }
                      return;
                    }

                    final completed = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PersonalInformationAdultsView(
                          isFromAddAdult: _incomeSource == "Yes",
                          hasNoIncome: _incomeSource != "Yes",
                          isInviteFlow: true,
                          inviteFirstName: _firstNameController.text.trim(),
                          inviteLastName: _lastNameController.text.trim(),
                          inviteAge: _dateOfBirth != null ? _calculateAge(_dateOfBirth!) : null,
                          tenantStayId: widget.tenantStayId,
                        ),
                      ),
                    );

                    if (completed == true && mounted) {
                      Navigator.pop(context, occupant);
                    }
                  },
                ),
              ),
            ],
          ),
          if (MediaQuery.of(context).viewInsets.bottom > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(
                focusNodes: [_firstNameFocus, _lastNameFocus],
                doneLabel: 'Done',
                onDone: () => FocusScope.of(context).unfocus(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRelationshipDropdown() {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(
        color: AppColors.backButtonBorderColor,
        width: 1.5,
      ),
    );

    return DropdownButtonFormField2<RelationshipType>(
      value: _relationship,
      isExpanded: true,
      decoration: InputDecoration(
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        contentPadding: EdgeInsets.only(right: 12.w),
      ),
      hint: Text(
        AppLocalizations.of(context).inviteTenantSelect,
        style: AppTextStyleSU.regular16(AppColors.lightText),
      ),
      items:
          RelationshipType.values
              .map(
                (item) =>
                    DropdownMenuItem(value: item, child: Text(item.label)),
              )
              .toList(),
      onChanged: (value) {
        setState(() {
          _relationship = value;
        });
      },
      iconStyleData: const IconStyleData(
        icon: Icon(Icons.keyboard_arrow_down, color: AppColors.primaryColor),
        iconSize: 24,
      ),
      selectedItemBuilder: (context) {
        return RelationshipType.values.map((item) {
          return Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyleSU.regular16(AppColors.primaryText),
          );
        }).toList();
      },
      style: AppTextStyleSU.regular16(AppColors.textBlackColor),
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.white,
        ),
        elevation: 4,
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  Widget _buildDateOfBirthField() {
    return GestureDetector(
      onTap: () async {
        final DateTime now = DateTime.now();
        final DateTime initialDate =
            _dateOfBirth ?? DateTime(now.year - 18, now.month, now.day);

        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: DateTime(1924),
          lastDate: DateTime.now(),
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
                    foregroundColor: AppColors.primaryColor,
                  ),
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          setState(() {
            _dateOfBirth = picked;
            // Clear income if now under 18
            if (_isUnder18) _incomeSource = null;
          });
        }
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.backButtonBorderColor,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _dateOfBirth != null
                    ? '${_dateOfBirth!.day.toString().padLeft(2, '0')}/${_dateOfBirth!.month.toString().padLeft(2, '0')}/${_dateOfBirth!.year}'
                    : AppLocalizations.of(context).inviteTenantChooseDate,
                style: AppTextStyleSU.regular14(
                  _dateOfBirth != null
                      ? AppColors.primaryText
                      : AppColors.lightText,
                ),
              ),
            ),
            if (_dateOfBirth == null)
              Icon(
                Icons.calendar_today_outlined,
                color: AppColors.primaryColor,
                size: 20.sp,
              ),
            if (_dateOfBirth != null)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.fieldBorderColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  _getAgeText(_dateOfBirth!),
                  style: AppTextStyleSU.regular14(AppColors.lightText),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeDropdown() {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(
        color: AppColors.backButtonBorderColor,
        width: 1.5,
      ),
    );

    return DropdownButtonFormField2<String>(
      value: _incomeSource,
      isExpanded: true,
      decoration: InputDecoration(
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        contentPadding: EdgeInsets.only(right: 12.w),
      ),
      hint: Text(
        AppLocalizations.of(context).inviteTenantSelect,
        style: AppTextStyleSU.regular16(AppColors.lightText),
      ),
      items:
          ['Yes', 'No']
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
      onChanged: (value) {
        setState(() {
          _incomeSource = value;
        });
      },
      iconStyleData: const IconStyleData(
        icon: Icon(Icons.keyboard_arrow_down, color: AppColors.primaryColor),
        iconSize: 24,
      ),
      style: AppTextStyleSU.regular16(AppColors.textBlackColor),
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.white,
        ),
        elevation: 4,
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  Map<String, dynamic> _buildOccupantResult() {
    final first = _firstNameController.text.trim();
    final last = _lastNameController.text.trim();
    final displayName = '$first ${last.isNotEmpty ? '${last[0]}.' : ''}';
    return {
      "name": displayName,
      "isCompleted": true,
    };
  }

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  String _getAgeText(DateTime birthDate) {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;
    int days = now.day - birthDate.day;

    if (days < 0) {
      months--;
      days += DateTime(now.year, now.month, 0).day;
    }
    if (months < 0) {
      years--;
      months += 12;
    }

    if (years > 0) return '$years yrs.';
    if (months > 0) return '$months mos.';
    return '$days days';
  }
}
