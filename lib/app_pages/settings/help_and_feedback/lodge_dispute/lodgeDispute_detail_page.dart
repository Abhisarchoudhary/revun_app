import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/create_dispute/cubit/create_dispute_cubit.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/create_dispute/cubit/create_dispute_state.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/log_dispute_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class LodgeDisputeDetailsScreen extends StatefulWidget {
  const LodgeDisputeDetailsScreen({super.key});

  @override
  State<LodgeDisputeDetailsScreen> createState() =>
      _LodgeDisputeDetailsScreenState();
}

class _LodgeDisputeDetailsScreenState extends State<LodgeDisputeDetailsScreen> {
  String? _selectedCoreIssue;
  static const List<String> _issueOptions = [
    'Financial Discrepancy',
    'Service Non-Delivery/Quality',
    'Contractual Misrepresentation',
    'Professional Conduct',
  ];

  String? _selectedPropertyId;
  String? _selectedUserId;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isKeyboardVisible = false;
  Timer? _searchDebounce;
  final ScrollController _propertyScrollController = ScrollController();
  final ScrollController _tenantScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<CreateDisputeCubit>().fetchTenants(reset: true);
    context.read<CreateDisputeCubit>().fetchProperties(reset: true);
    _searchController.addListener(_onSearchChanged);
    _searchFocusNode.addListener(_onFocusChanged);
    _propertyScrollController.addListener(_onPropertyScroll);
    _tenantScrollController.addListener(_onTenantScroll);
  }

  void _onFocusChanged() {
    final hasFocus = _searchFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchFocusNode.removeListener(_onFocusChanged);
    _searchFocusNode.dispose();
    _searchController.dispose();
    _propertyScrollController.dispose();
    _tenantScrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      context.read<CreateDisputeCubit>().fetchTenants(
        search: _searchController.text.trim(),
        reset: true,
      );
    });
  }

  void _onPropertyScroll() {
    final c = context.read<CreateDisputeCubit>();
    if (_propertyScrollController.position.pixels >=
        _propertyScrollController.position.maxScrollExtent - 100) {
      c.loadMoreProperties();
    }
  }

  void _onTenantScroll() {
    final c = context.read<CreateDisputeCubit>();
    if (_tenantScrollController.position.pixels >=
        _tenantScrollController.position.maxScrollExtent - 100) {
      c.loadMoreTenants();
    }
  }

  bool get _isFormValid =>
      _selectedCoreIssue != null &&
      _selectedCoreIssue!.isNotEmpty &&
      _selectedPropertyId != null &&
      _selectedPropertyId!.isNotEmpty &&
      _selectedUserId != null &&
      _selectedUserId!.isNotEmpty;

  String? get _validationError {
    if (_selectedCoreIssue == null || _selectedCoreIssue!.isEmpty) {
      return 'Please select the core issue.';
    }
    if (_selectedPropertyId == null || _selectedPropertyId!.isEmpty) {
      return 'Please select a property.';
    }
    if (_selectedUserId == null || _selectedUserId!.isEmpty) {
      return 'Please select who the dispute is against.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).lodgeDisputeCaseTitle,
      ),
      body: BlocConsumer<CreateDisputeCubit, CreateDisputeState>(
        listener: (context, state) {
          if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red,
              ),
            );
            context.read<CreateDisputeCubit>().clearError();
          }
        },
        builder: (context, state) {
          return Stack(
            children: [
              Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 30,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryColor,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).lodgeDisputeHeadingPart1,
                            ),
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).lodgeDisputeHeadingHighlight,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.blueSegment,
                              ),
                            ),
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).lodgeDisputeHeadingPart2,
                            ),
                          ],
                        ),
                      ),
                      30.verticalSpace,

                      _buildLabel(
                        AppLocalizations.of(context).lodgeDisputeCoreIssueLabel,
                        isRequired: true,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 0),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.backButtonBorderColor,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonFormField2<String>(
                          isExpanded: true,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                          ),
                          hint: Text(
                            AppLocalizations.of(
                              context,
                            ).lodgeDisputeSelectPlaceholder,
                            style: AppTextStyleSU.regular18(
                              AppColors.buttonDisabledColor,
                            ),
                          ),
                          value: _selectedCoreIssue,
                          items:
                              _issueOptions
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(
                                        e,
                                        style: AppTextStyleSU.regular16(
                                          AppColors.primaryColor,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                          validator: (value) {
                            if (value == null)
                              return AppLocalizations.of(
                                context,
                              ).lodgeDisputeSelectCoreIssueError;
                            return null;
                          },
                          onChanged:
                              (val) => setState(() => _selectedCoreIssue = val),
                          buttonStyleData: const ButtonStyleData(
                            padding: EdgeInsets.only(right: 8),
                          ),
                          iconStyleData: const IconStyleData(
                            icon: Icon(
                              Icons.keyboard_arrow_down,
                              color: AppColors.subTextColor2,
                            ),
                            iconSize: 24,
                          ),
                          dropdownStyleData: DropdownStyleData(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(12),
                                bottomRight: Radius.circular(12),
                              ),
                              color: Colors.white,
                            ),
                            elevation: 4,
                            offset: const Offset(0, 0),
                          ),
                          menuItemStyleData: const MenuItemStyleData(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      _buildLabel(
                        AppLocalizations.of(
                          context,
                        ).lodgeDisputePropertyLabel,
                        isRequired: true,
                      ),
                      const SizedBox(height: 12),
                      _buildPropertiesSection(state),
                      const SizedBox(height: 24),

                      _buildLabel(
                        AppLocalizations.of(
                          context,
                        ).lodgeDisputeAgainstLabel,
                        isRequired: true,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(context).search,
                          hintStyle: AppTextStyleSU.regular16(
                            AppColors.subTextColor2,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppColors.subTextColor2,
                          ),
                          suffixIcon:
                              _searchController.text.isNotEmpty
                                  ? IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      size: 18,
                                      color: AppColors.subTextColor2,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      FocusScope.of(context).unfocus();
                                    },
                                  )
                                  : null,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.backButtonBorderColor,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildTenantsSection(state),
                      // if (_validationError != null &&
                      //     _validationError!.isNotEmpty) ...[
                      //   const SizedBox(height: 8),
                      //   Text(
                      //     _validationError!,
                      //     style: AppTextStyleSU.regular14(Colors.red),
                      //   ),
                      // ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: AppCommonButtonContainer(
                  text: AppLocalizations.of(context).continueButton,
                  onPressed: () {
                    if (_isFormValid) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => DisputeTimelineScreen(
                                coreIssue: _selectedCoreIssue!,
                                propertyId: _selectedPropertyId!,
                                disputedAgainstId: _selectedUserId!,
                              ),
                        ),
                      );
                    }
                  },
                  isDisabled: !_isFormValid,
                  height: 50.h,
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
            ],
          ),
              if (_isKeyboardVisible)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  child: KeyboardToolbar(focusNodes: [_searchFocusNode]),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.regular16(AppColors.subTextColor2),
        children: [
          TextSpan(text: text),
          if (isRequired)
            const TextSpan(
              text: '*',
              style: TextStyle(color: Colors.red, fontSize: 20),
            ),
        ],
      ),
    );
  }

  Widget _buildPropertiesSection(CreateDisputeState state) {
    if (state.isLoadingProperties && state.properties.isEmpty) {
      return Center(
        child: const SizedBox(
          height: 20,
          width: 20,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }
    if (state.properties.isEmpty) {
      return Container(
        height: 80,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.backButtonBorderColor),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          AppLocalizations.of(context).lodgeDisputeNoProperties,
          style: AppTextStyleSU.regular16(AppColors.subTextColor2),
        ),
      );
    }
    return SizedBox(
      height: 80,
      child: ListView.separated(
        controller: _propertyScrollController,
        scrollDirection: Axis.horizontal,
        itemCount: state.properties.length + (state.hasMoreProperties ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          if (index == state.properties.length) {
            return state.isLoadingMoreProperties
                ? Center(
                  child: const SizedBox(
                    height: 20,
                    width: 20,
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
                : const SizedBox.shrink();
          }
          final prop = state.properties[index];
          final isSelected = _selectedPropertyId == prop.id;
          return GestureDetector(
            onTap: () => setState(() => _selectedPropertyId = prop.id),
            child: Container(
              width: 260,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      isSelected
                          ? AppColors.primaryColor
                          : AppColors.backButtonBorderColor,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey.shade200,
                      child:
                          prop.thumbnailUrl != null
                              ? Image.network(
                                prop.thumbnailUrl!.toString(),
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (_, __, ___) => const Icon(
                                      Icons.home,
                                      color: Colors.grey,
                                    ),
                              )
                              : const Icon(Icons.home, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          prop.address ?? '—',
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          [prop.city, prop.province]
                              .where(
                                (e) => e != null && e.toString().isNotEmpty,
                              )
                              .join(', '),
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTenantsSection(CreateDisputeState state) {
    if (state.isLoadingTenants && state.tenants.isEmpty) {
      return Center(
        child: const SizedBox(
          height: 20,
          width: 20,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }
    if (state.tenants.isEmpty) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Icon(
                Icons.person_off_outlined,
                size: 48,
                color: AppColors.subTextColor2.withOpacity(0.5),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context).lodgeDisputeNoUser,
                style: AppTextStyleSU.regular16(AppColors.subTextColor2),
              ),
            ],
          ),
        ),
      );
    }
    return SizedBox(
      height: 56,
      child: ListView.separated(
        controller: _tenantScrollController,
        scrollDirection: Axis.horizontal,
        itemCount: state.tenants.length + (state.hasMoreTenants ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          if (index == state.tenants.length) {
            return state.isLoadingMoreTenants
                ? Center(
                  child: const SizedBox(
                    height: 20,
                    width: 20,
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
                : const SizedBox.shrink();
          }
          final user = state.tenants[index];
          final isSelected = _selectedUserId == user.id;
          return GestureDetector(
            onTap: () => setState(() => _selectedUserId = user.id),
            child: Container(
              padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color:
                      isSelected
                          ? AppColors.primaryColor
                          : AppColors.backButtonBorderColor,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18.r,
                    backgroundImage:
                        user.profilePhotoUrl != null
                            ? NetworkImage(user.profilePhotoUrl!)
                            : null,
                    backgroundColor: Colors.grey.shade200,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    user.displayName,
                    style: AppTextStyleSU.regular16(AppColors.primaryColor),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
