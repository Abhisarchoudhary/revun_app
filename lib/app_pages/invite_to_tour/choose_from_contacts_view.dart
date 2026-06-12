import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/auth_services.dart';
import 'package:revun/api/api_service/tenant_services.dart';
import 'package:revun/api/api_service/tour_and_task_services.dart';
import 'package:revun/app_pages/auth/model/request_models/signup_model.dart';
import 'package:revun/models/tenant_search/tenant_search_response.dart';
import 'package:revun/app_pages/invite_to_tour/widgets/contact_list_item.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class _Contact {
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String countryCode;
  final String countryISOCode;
  final String? imageAsset;

  const _Contact({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    // ignore: unused_element_parameter
    this.countryCode = '+1',
    // ignore: unused_element_parameter
    this.countryISOCode = 'CA',
    // ignore: unused_element_parameter
    this.imageAsset,
  });

  String get name => '$firstName $lastName'.trim();
  String get key => phoneNumber.replaceAll(RegExp(r'\D'), '');
}

class ChooseFromContactsView extends StatefulWidget {
  final String? tourId;

  const ChooseFromContactsView({super.key, this.tourId});

  @override
  State<ChooseFromContactsView> createState() => _ChooseFromContactsViewState();
}

class _ChooseFromContactsViewState extends State<ChooseFromContactsView> {
  final _searchController = TextEditingController();
  final Set<String> _selectedKeys = {};
  bool _isSending = false;

  static const List<_Contact> _favorites = [
    _Contact(
      firstName: 'Amelia',
      lastName: 'W',
      email: 'amelia.w@example.com',
      phoneNumber: '4165550001',
      imageAsset: ImagePath.person6,
    ),
  ];

  static const List<_Contact> _recent = [
    _Contact(
      firstName: 'Amelia',
      lastName: 'W',
      email: 'amelia.w@example.com',
      phoneNumber: '4165550001',
      imageAsset: ImagePath.person6,
    ),
    _Contact(
      firstName: 'Bella',
      lastName: 'F',
      email: 'bella.f@example.com',
      phoneNumber: '4165550002',
      imageAsset: ImagePath.dummyperson,
    ),
  ];

  static const Map<String, List<_Contact>> _alpha = {
    'A': [
      _Contact(
        firstName: 'Aiden',
        lastName: 'O',
        email: 'aiden.o@example.com',
        phoneNumber: '4165550003',
        imageAsset: ImagePath.person3,
      ),
      _Contact(
        firstName: 'Amelia',
        lastName: 'W',
        email: 'amelia.w@example.com',
        phoneNumber: '4165550001',
        imageAsset: ImagePath.person6,
      ),
      _Contact(
        firstName: 'Asher',
        lastName: 'S',
        email: 'asher.s@example.com',
        phoneNumber: '4165550004',
        imageAsset: ImagePath.person4,
      ),
    ],
    'B': [
      _Contact(
        firstName: 'Benny',
        lastName: 'T',
        email: 'benny.t@example.com',
        phoneNumber: '4165550005',
        imageAsset: ImagePath.person5,
      ),
      _Contact(
        firstName: 'Bella',
        lastName: 'F',
        email: 'bella.f@example.com',
        phoneNumber: '4165550002',
        imageAsset: ImagePath.dummyperson,
      ),
    ],
  };

  late final List<_Section> _sections = _buildDedupedSections();
  late final Map<String, _Contact> _byKey = {
    for (final s in _sections)
      for (final c in s.contacts) c.key: c,
  };

  List<_Section> _buildDedupedSections() {
    final taken = <String>{};
    final result = <_Section>[];

    List<_Contact> filter(List<_Contact> list) {
      final out = <_Contact>[];
      for (final c in list) {
        if (c.key.isEmpty) continue;
        if (taken.add(c.key)) out.add(c);
      }
      return out;
    }

    // Precedence: Favorites > Recent > alphabetical sections.
    final fav = filter(_favorites);
    if (fav.isNotEmpty) result.add(_Section('Favorites', fav));

    final rec = filter(_recent);
    if (rec.isNotEmpty) result.add(_Section('Recent', rec));

    for (final entry in _alpha.entries) {
      final sec = filter(entry.value);
      if (sec.isNotEmpty) result.add(_Section(entry.key, sec));
    }
    return result;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleContact(String key) {
    setState(() {
      if (!_selectedKeys.add(key)) _selectedKeys.remove(key);
    });
  }

  Future<void> _onSendInvite() async {
    final tourId = widget.tourId;
    if (tourId == null || tourId.isEmpty) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).inviteToTourMissingTourReference,
        type: ToastType.error,
      );
      return;
    }
    if (_isSending || _selectedKeys.isEmpty) return;

    setState(() => _isSending = true);

    int invited = 0;
    int failed = 0;

    try {
      for (final key in _selectedKeys) {
        final contact = _byKey[key];
        if (contact == null) {
          failed++;
          continue;
        }
        final guestId = await _resolveOrCreateGuestId(contact);
        if (guestId == null) {
          failed++;
          continue;
        }
        final ok = await TourAndTaskServices.inviteGuestToTour(
          tourId: tourId,
          guestId: guestId,
        );
        if (ok) {
          invited++;
        } else {
          failed++;
        }
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }

    if (!mounted) return;
    if (invited > 0) {
      ShowAppMessage.showToast(
        failed == 0
            ? 'Invited $invited contact${invited == 1 ? '' : 's'} to tour.'
            : 'Invited $invited, $failed failed.',
        type: failed == 0 ? ToastType.success : ToastType.info,
      );
      Navigator.pop(context, true);
    }
  }

  Future<String?> _resolveOrCreateGuestId(_Contact contact) async {
    final phoneKey = contact.key;
    if (phoneKey.isEmpty) return null;

    final search = await TenantServices.searchTenants(phoneKey);
    TenantSearchItem? match;
    for (final t in search?.tenants ?? const <TenantSearchItem>[]) {
      if (t.phoneNumber.replaceAll(RegExp(r'\D'), '') == phoneKey) {
        match = t;
        break;
      }
    }
    if (match != null && match.id.isNotEmpty) {
      return match.id;
    }

    final response = await AuthServices.createUser(
      SignUpModel(
        firstName: contact.firstName,
        lastName: contact.lastName,
        email: contact.email,
        countryCode: contact.countryCode,
        countryISOCode: contact.countryISOCode,
        phoneNumber: phoneKey,
        platform: Platform.isAndroid ? 'android' : 'ios',
        termsAccepted: true,
        preferredLanguage: 'en',
      ),
    );
    if (response?.status == true || response?.success == true) {
      return response?.data?.tenant?.id;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            if (_selectedKeys.isNotEmpty) _buildSelectedNames(),
            Expanded(child: _buildContactList()),
            if (_selectedKeys.isNotEmpty) _buildSendButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Padding(
              padding: EdgeInsets.all(8.w),
              child: SvgPicture.string(
                _backArrowSvg,
                height: 24.h,
                width: 24.w,
              ),
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: Container(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: AppColors.dividerColor,
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Row(
                children: [
                  SvgPicture.string(_searchSvg, height: 16.h, width: 16.w),
                  8.horizontalSpace,
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context).inviteToTourSearchHint,
                        hintStyle: AppTextStyleSU.regular16(
                          AppColors.textSecondary,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedNames() {
    final names = _selectedKeys
        .map((k) => _byKey[k]?.name)
        .whereType<String>()
        .toList();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Text(
        names.join(', '),
        style: AppTextStyleSU.regular16(AppColors.primaryText),
      ),
    );
  }

  Widget _buildContactList() {
    final query = _searchController.text.trim().toLowerCase();
    final visible = query.isEmpty
        ? _sections
        : _sections
            .map(
              (s) => _Section(
                s.title,
                s.contacts
                    .where(
                      (c) =>
                          c.name.toLowerCase().contains(query) ||
                          c.email.toLowerCase().contains(query) ||
                          c.phoneNumber.contains(query),
                    )
                    .toList(),
              ),
            )
            .where((s) => s.contacts.isNotEmpty)
            .toList();

    return ListView(
      children: visible.map((section) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ContactSectionHeader(title: section.title),
            ...section.contacts.map((contact) {
              return ContactListItem(
                name: contact.name,
                imageAsset: contact.imageAsset,
                showCheckbox: true,
                isSelected: _selectedKeys.contains(contact.key),
                onTap: () => _toggleContact(contact.key),
              );
            }),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildSendButton() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: AppCommonButton(
          text: _isSending
              ? AppLocalizations.of(context).inviteToTourSending
              : AppLocalizations.of(context).inviteToTourSendInvite,
          isDisabled: _isSending,
          backgroundColor: AppColors.newPrimaryColor,
          borderColor: AppColors.newPrimaryColor,
          onPressed: _onSendInvite,
          width: double.infinity,
          height: 50.h,
        ),
      ),
    );
  }

  static const _backArrowSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 19l-7-7 7-7" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const _searchSvg =
      '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<circle cx="7" cy="7" r="5.25" stroke="#6E7787" stroke-width="1.5"/>
<path d="M14 14l-3-3" stroke="#6E7787" stroke-width="1.5" stroke-linecap="round"/>
</svg>''';
}

class _Section {
  final String title;
  final List<_Contact> contacts;
  _Section(this.title, this.contacts);
}
