import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' as intl;
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/app_pages/settings/cubit/validate_password_cubit.dart';
import 'package:revun/app_pages/settings/privacy_and_security/authenticate_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class ExportDataScreen extends StatefulWidget {
  const ExportDataScreen({super.key});

  @override
  State<ExportDataScreen> createState() => _ExportDataScreenState();
}

class _ExportDataScreenState extends State<ExportDataScreen> {
  TextEditingController fromDateController = TextEditingController();
  TextEditingController toDateController = TextEditingController();
  bool isShowFilter = false;
  DateTime? _visibleDate;
  // State for Date Pickers
  DateTime? _fromDate;
  DateTime? _toDate;

  // State for Checkboxes (label -> API include value)
  final Map<String, String> _exportOptionKeys = {
    'Profile & account info': 'profile',
    'Financial records': 'financial_records',
    'Documents': 'documents',
    'Chat history and media': 'chat_history_and_media',
  };
  final Map<String, bool> _exportOptions = {
    'Profile & account info': true,
    'Financial records': true,
    'Documents': true,
    'Chat history and media': false,
  };

  // Helper to pick date
  Future<void> _pickDate(bool isFromDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        // Theme customization to match app colors inside the picker
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryColor,
              onPrimary: Colors.white,
              onSurface: AppColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isFromDate) {
          _fromDate = picked;
        } else {
          _toDate = picked;
        }
      });
    }
  }

  // Helper to format date string
  String _formatDate(DateTime? date) {
    if (date == null) return '--/--/----';
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  /// Parse dd/MM/yyyy to DateTime. Returns null if invalid.
  DateTime? _parseDate(String value) {
    if (value.trim().isEmpty) return null;
    try {
      return intl.DateFormat('dd/MM/yyyy').parse(value.trim());
    } catch (_) {
      return null;
    }
  }

  /// Format DateTime to yyyy-MM-dd for API
  String _toApiDate(DateTime d) {
    return intl.DateFormat('yyyy-MM-dd').format(d);
  }

  /// Build include list for API from selected checkboxes
  List<String> _getIncludeList() {
    final list = <String>[];
    for (final entry in _exportOptions.entries) {
      if (entry.value) {
        final apiKey = _exportOptionKeys[entry.key];
        if (apiKey != null) list.add(apiKey);
      }
    }
    return list;
  }

  void _onNext() {
    // Validation: From date required
    if (fromDateController.text.trim().isEmpty) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).settingsExportSelectFromDate,
        type: ToastType.error,
      );
      return;
    }
    // Validation: To date required
    if (toDateController.text.trim().isEmpty) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).settingsExportSelectToDate,
        type: ToastType.error,
      );
      return;
    }
    final fromDate = _parseDate(fromDateController.text);
    final toDate = _parseDate(toDateController.text);
    if (fromDate == null || toDate == null) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).settingsExportInvalidDateFormat,
        type: ToastType.error,
      );
      return;
    }
    if (toDate.isBefore(fromDate)) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).settingsExportToDateAfterFromDate,
        type: ToastType.error,
      );
      return;
    }
    final include = _getIncludeList();
    if (include.isEmpty) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).settingsExportSelectAtLeastOne,
        type: ToastType.error,
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => BlocProvider(
              create: (_) => ValidatePasswordCubit(),
              child: AuthenticationScreen(
                exportFrom: _toApiDate(fromDate),
                exportTo: _toApiDate(toDate),
                exportInclude: include,
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).settingsExportDataTitle),
      // Use Column + Expanded to push the button to the bottom
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header & Description
            Text(
              AppLocalizations.of(context).settingsExportRequestArchive,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            24.verticalSpace,
            Text(
              AppLocalizations.of(context).settingsExportDescription,
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor2,
              ).copyWith(height: 1.5),
            ),
            30.verticalSpace,
            Padding(
              padding: EdgeInsets.all(0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(
                          AppLocalizations.of(context).settingsExportFrom,
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryColor,
                          ),
                        ),
                      ),

                      SizedBox(
                        width: 170.w,
                        child: MyAccountTextField(
                          labelTextSize: 16,
                          labelWidget: SizedBox.shrink(),
                          labelSpace: 0.verticalSpace,
                          readOnly: true,
                          hintText: AppLocalizations.of(context).settingsExportDateHint,
                          suffixIcon: SizedBox(
                            height: 24.h,
                            width: 24.w,
                            child: Center(
                              child: SvgIcon(
                                assetPath: ImagePath.calenderIcon,
                                height: 24.h,
                                width: 24.w,
                              ),
                            ),
                          ),
                          onTap: () async {
                            final picked = await showCustomDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now().subtract(
                                const Duration(days: 365),
                              ),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                            );
                            if (picked != null) {
                              // context.read<RentalPreferencesCubit>().updateMoveInDate(
                              //   picked,
                              // );
                              fromDateController.text = intl.DateFormat(
                                'dd/MM/yyyy',
                              ).format(picked);
                              setState(() {});
                            }
                          },
                          controller: fromDateController,
                        ),
                      ),
                    ],
                  ),
                  16.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(
                          AppLocalizations.of(context).settingsExportTo,
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryColor,
                          ),
                        ),
                      ),

                      SizedBox(
                        width: 170.w,
                        child: MyAccountTextField(
                          labelTextSize: 16,
                          labelWidget: SizedBox.shrink(),
                          labelSpace: 0.verticalSpace,
                          readOnly: true,
                          hintText: AppLocalizations.of(context).settingsExportDateHint,
                          suffixIcon: SizedBox(
                            height: 24.h,
                            width: 24.w,
                            child: Center(
                              child: SvgIcon(
                                assetPath: ImagePath.calenderIcon,
                                height: 24.h,
                                width: 24.w,
                              ),
                            ),
                          ),
                          onTap: () async {
                            final picked = await showCustomDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now().subtract(
                                const Duration(days: 365),
                              ),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                            );
                            if (picked != null) {
                              // context.read<RentalPreferencesCubit>().updateMoveInDate(
                              //   picked,
                              // );
                              toDateController.text = intl.DateFormat(
                                'dd/MM/yyyy',
                              ).format(picked);
                              setState(() {});
                            }
                          },
                          controller: toDateController,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 2. Date Pickers
            // _buildDateRow('From', _fromDate, () => _pickDate(true)),
            // const SizedBox(height: 16),
            // _buildDateRow('To', _toDate, () => _pickDate(false)),
            const SizedBox(height: 30),

            // 3. Checkbox Options
            // Using Expanded here allows the list to take available space,
            // but since the list is small, we can just iterate.
            ..._exportOptions.keys.map((key) {
              return _buildCheckboxOption(
                label: key,
                value: _exportOptions[key]!,
                onChanged: (bool? newValue) {
                  setState(() {
                    _exportOptions[key] = newValue ?? false;
                  });
                },
              );
            }),

            const Spacer(), // Pushes the button to the bottom
            // 4. Next Button
            Padding(
              padding: EdgeInsets.fromLTRB(0, 12, 0, 20),
              child: AppCommonButtonContainer(
                text: AppLocalizations.of(context).next,
                onPressed: _onNext,
                isDisabled: false,
                height: 50.h,
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget for Date Row (Label + Input Box)
  Widget _buildDateRow(String label, DateTime? date, VoidCallback onTap) {
    return Row(
      children: [
        // Label width fixed to align boxes
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: AppTextStyleSU.regular16(AppColors.primaryColor),
          ),
        ),
        const SizedBox(width: 16),
        // Input Box
        Expanded(
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.disableButtonColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDate(date),
                    style: TextStyle(
                      fontSize: 14,
                      color:
                          date == null
                              ? AppColors.subTextColor2
                              : AppColors.primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                    color: AppColors.primaryColor,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Maps an export option logic key to its localized display label.
  String _localizedOptionLabel(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context);
    switch (key) {
      case 'Profile & account info':
        return l10n.settingsExportOptionProfileAccountInfo;
      case 'Financial records':
        return l10n.settingsExportOptionFinancialRecords;
      case 'Documents':
        return l10n.settingsExportOptionDocuments;
      case 'Chat history and media':
        return l10n.settingsExportOptionChatHistoryMedia;
      default:
        return key;
    }
  }

  // Widget for Custom Checkbox Row
  Widget _buildCheckboxOption({
    required String label,
    required bool value,
    required Function(bool?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: InkWell(
        onTap: () => onChanged(!value), // Allow tapping the whole row
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        child: Row(
          children: [
            // Custom sized Checkbox with custom shape
            SizedBox(
              height: 24.sp,
              width: 24.sp,
              child: Transform.scale(
                scale: 1.1,
                child: Checkbox(
                  materialTapTargetSize:
                      MaterialTapTargetSize.shrinkWrap, // Removes extra padding
                  visualDensity: VisualDensity.compact, // R
                  value: value,
                  onChanged: onChanged,
                  activeColor: AppColors.primaryColor,
                  checkColor: AppColors.textWhiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      4,
                    ), // Square with slight radius
                  ),
                  side: const BorderSide(
                    color:
                        AppColors.primaryColor, // Border color when unchecked
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              _localizedOptionLabel(context, label),
              style: AppTextStyleSU.regular16(AppColors.primaryColor).copyWith(
                fontWeight: FontWeight.w400, // Slightly lighter than headers
              ),
            ),
          ],
        ),
      ),
    );
  }
}
