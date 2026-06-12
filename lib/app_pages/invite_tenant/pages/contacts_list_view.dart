import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/auth_services.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/model/request_models/signup_model.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/reserve/add_occupant_request.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

/// Lightweight view model wrapping a device [Contact] with the data we display.
class _ContactItem {
  final String id;
  final String name;
  final String? phone;
  final Uint8List? photo;

  const _ContactItem({
    required this.id,
    required this.name,
    this.phone,
    this.photo,
  });
}

class ContactsListView extends StatefulWidget {
  final String? tenantStayId;

  const ContactsListView({super.key, this.tenantStayId});

  @override
  State<ContactsListView> createState() => _ContactsListViewState();
}

enum _ContactsState { loading, denied, loaded }

class _ContactsListViewState extends State<ContactsListView> {
  final TextEditingController _searchController = TextEditingController();

  _ContactItem? _selectedContact;
  String _searchQuery = '';
  bool _isSubmitting = false;

  _ContactsState _state = _ContactsState.loading;
  List<_ContactItem> _allContacts = [];

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() => _state = _ContactsState.loading);

    // Works for both Android and iOS — shows the native permission prompt.
    final status = await FlutterContacts.permissions.request(
      PermissionType.read,
    );
    if (!mounted) return;

    final granted =
        status == PermissionStatus.granted ||
        status == PermissionStatus.limited;
    if (!granted) {
      setState(() => _state = _ContactsState.denied);
      return;
    }

    final contacts = await FlutterContacts.getAll(
      properties: {ContactProperty.phone, ContactProperty.photoThumbnail},
    );
    if (!mounted) return;

    final items = <_ContactItem>[];
    for (final c in contacts) {
      final name = (c.displayName ?? '').trim();
      if (name.isEmpty) continue;
      items.add(
        _ContactItem(
          id: c.id ?? name,
          name: name,
          phone: c.phones.isNotEmpty ? c.phones.first.number : null,
          photo: c.photo?.thumbnail,
        ),
      );
    }
    items.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );

    setState(() {
      _allContacts = items;
      _state = _ContactsState.loaded;
    });
  }

  List<_ContactItem> get _filteredContacts {
    if (_searchQuery.isEmpty) return _allContacts;
    final query = _searchQuery.toLowerCase();
    return _allContacts
        .where(
          (c) =>
              c.name.toLowerCase().contains(query) ||
              (c.phone?.toLowerCase().contains(query) ?? false),
        )
        .toList();
  }

  Map<String, List<_ContactItem>> get _groupedContacts {
    final map = <String, List<_ContactItem>>{};
    for (final c in _filteredContacts) {
      final first = c.name[0].toUpperCase();
      final letter = RegExp(r'[A-Z]').hasMatch(first) ? first : '#';
      map.putIfAbsent(letter, () => []).add(c);
    }
    return Map.fromEntries(
      map.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).inviteTenantContacts),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).search,
                hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
                prefixIcon: Icon(Icons.search, color: AppColors.lightText),
                filled: true,
                fillColor: AppColors.fieldBorderColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 12.h),
              ),
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ),

          // Selected name display
          if (_selectedContact != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _selectedContact!.name,
                  style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
                ),
              ),
            ),

          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar:
          _selectedContact != null
              ? Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
                child: AppCommonButton(
                  text: AppLocalizations.of(context).continueButton,
                  isLoading: _isSubmitting,
                  backgroundColor: AppColors.newPrimaryColor,
                  onPressed: _onContinue,
                ),
              )
              : null,
    );
  }

  /// Creates the tenant via `/auth/signup` with the contact details we have,
  /// then continues to the user information screen on success.
  Future<void> _onContinue() async {
    final contact = _selectedContact;
    if (contact == null || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    // Logged-in tenant adding the occupant; read before the async gaps below.
    final currentTenantId = context.read<AuthCubit>().state.userData?.id;

    String? newTenantId;
    try {
      final nameParts = contact.name.trim().split(RegExp(r'\s+'));
      final firstName = nameParts.first;
      final lastName =
          nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
      final phone = _parsePhone(contact.phone);

      final response = await AuthServices.createUser(
        SignUpModel(
          firstName: firstName,
          lastName: lastName,
          phoneNumber: phone.nationalNumber,
          countryCode: phone.countryCode,
          countryISOCode: phone.isoCode,
          platform: Platform.isAndroid ? 'android' : 'ios',
          termsAccepted: true,
          preferredLanguage: 'en',
        ),
      );

      if (response?.status != true && response?.success != true) {
        // BaseService already surfaces the error toast.
        return;
      }
      newTenantId = response?.data?.tenant?.id;

      if (newTenantId != null) {
        await MyStaysService.addOccupant(
          AddOccupantRequest(
            occupantId: newTenantId,
            tenantId: currentTenantId,
            tenantStayId: widget.tenantStayId,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }

    if (!mounted) return;

    final result = await NavigationService.navigateTo(
      AppRoutes.userInformationView,
      arguments: {
        "userName": contact.name,
        "userPhone": contact.phone,
        if (newTenantId != null) "tenantId": newTenantId,
      },
    );
    if (result is Map<String, dynamic> && mounted) {
      Navigator.pop(context, result);
    }
  }

  /// Derives the dialing code, ISO code and national number from a contact's
  /// phone number. An embedded country code is only trusted when the number is
  /// in international (`+`) format — a local number's leading digits are not a
  /// dialing code — otherwise we fall back to Canada (+1 / CA).
  ({String countryCode, String isoCode, String nationalNumber}) _parsePhone(
    String? raw,
  ) {
    final input = (raw ?? '').trim();
    final digits = input.replaceAll(RegExp(r'\D'), '');

    if (input.startsWith('+')) {
      final data = PhoneCodes.getCountryDataByPhone(input);
      final code = data?.phoneCode;
      if (code != null && code.isNotEmpty && digits.length > code.length) {
        return (
          countryCode: '+$code',
          isoCode: data?.countryCode ?? 'CA',
          nationalNumber: digits.substring(code.length),
        );
      }
    }
    return (countryCode: '+1', isoCode: 'CA', nationalNumber: digits);
  }

  Widget _buildBody() {
    switch (_state) {
      case _ContactsState.loading:
        return const Center(child: CircularProgressIndicator());
      case _ContactsState.denied:
        return _buildDeniedState();
      case _ContactsState.loaded:
        if (_allContacts.isEmpty) {
          return _buildEmptyState(
            AppLocalizations.of(context).inviteTenantNoContactsFound,
          );
        }
        if (_filteredContacts.isEmpty) {
          return _buildEmptyState(
            AppLocalizations.of(context).inviteTenantNoContactsMatch,
          );
        }
        return ListView(
          children: [
            ..._groupedContacts.entries.map(
              (entry) => _buildLetterSection(entry.key, entry.value),
            ),
          ],
        );
    }
  }

  Widget _buildDeniedState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.contacts_outlined,
              size: 48.sp,
              color: AppColors.lightText,
            ),
            16.verticalSpace,
            Text(
              AppLocalizations.of(context).inviteTenantContactsPermissionRequired,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular16(AppColors.secondaryText),
            ),
            16.verticalSpace,
            TextButton(
              onPressed: () => FlutterContacts.permissions.openSettings(),
              child: Text(
                AppLocalizations.of(context).inviteTenantOpenSettings,
                style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyleSU.regular16(AppColors.secondaryText),
        ),
      ),
    );
  }

  Widget _buildLetterSection(String letter, List<_ContactItem> contacts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
          child: Text(
            letter,
            style: AppTextStyleSU.semiBold14(AppColors.lightText),
          ),
        ),
        ...contacts.map((c) => _buildContactTile(c)),
      ],
    );
  }

  Widget _buildContactTile(_ContactItem contact) {
    final isSelected = _selectedContact?.id == contact.id;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedContact = isSelected ? null : contact;
        });
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20.r,
              backgroundColor: AppColors.fieldBorderColor,
              backgroundImage:
                  contact.photo != null ? MemoryImage(contact.photo!) : null,
              child:
                  contact.photo == null
                      ? Text(
                        contact.name[0].toUpperCase(),
                        style: AppTextStyleSU.semiBold16(
                          AppColors.subTextColor,
                        ),
                      )
                      : null,
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                  if (contact.phone != null) ...[
                    2.verticalSpace,
                    Text(
                      contact.phone!,
                      style: AppTextStyleSU.regular14(AppColors.lightText),
                    ),
                  ],
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppColors.newPrimaryColor,
                size: 24.sp,
              ),
          ],
        ),
      ),
    );
  }
}
