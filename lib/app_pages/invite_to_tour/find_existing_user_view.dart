import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/tenant_services.dart';
import 'package:revun/api/api_service/tour_and_task_services.dart';
import 'package:revun/app_pages/invite_to_tour/scan_qr_view.dart';
import 'package:revun/app_pages/invite_to_tour/widgets/search_result_item.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tenant_search/tenant_search_response.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class FindExistingUserView extends StatefulWidget {
  final String? tourId;

  const FindExistingUserView({super.key, this.tourId});

  @override
  State<FindExistingUserView> createState() => _FindExistingUserViewState();
}

class _FindExistingUserViewState extends State<FindExistingUserView> {
  final _searchController = TextEditingController();
  bool _hasSearched = false;
  bool _isSearching = false;
  String? _invitingTenantId;
  Timer? _debounce;
  int _requestSeq = 0;

  List<TenantSearchItem> _searchResults = [];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    _debounce?.cancel();
    final trimmed = query.trim();

    // Phone input: hold off until the full number is entered, so we don't fire
    // partial-number lookups on every digit.
    if (_isPhoneInput(trimmed)) {
      if (_nationalDigitCount(trimmed) < _fullPhoneLength) {
        setState(() {
          _hasSearched = false;
          _searchResults = [];
          _isSearching = false;
        });
        return;
      }
      _debounce = Timer(const Duration(milliseconds: 400), () {
        _runSearch(trimmed);
      });
      return;
    }

    // Email (or other text) search.
    if (trimmed.length < 3) {
      setState(() {
        _hasSearched = trimmed.isNotEmpty;
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _runSearch(trimmed);
    });
  }

  // Canadian numbers are NANP: 10 national digits (3-digit area code + 7).
  static const int _fullPhoneLength = 10;

  // Treat input as a phone number when it has no letters and no '@'.
  bool _isPhoneInput(String value) {
    if (value.isEmpty) return false;
    return !RegExp(r'[a-zA-Z@]').hasMatch(value);
  }

  // Count national digits, dropping an optional NANP country code. A leading 1
  // is always the country code since NANP area codes start 2-9, so stripping it
  // keeps partial numbers like "1 416 555 123" from counting as complete.
  int _nationalDigitCount(String value) {
    var digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('1')) {
      digits = digits.substring(1);
    }
    return digits.length;
  }

  Future<void> _runSearch(String query) async {
    final seq = ++_requestSeq;
    setState(() {
      _hasSearched = true;
      _isSearching = true;
    });
    final response = await TenantServices.searchTenants(query);
    if (!mounted || seq != _requestSeq) return;
    setState(() {
      _isSearching = false;
      _searchResults = response?.tenants ?? [];
    });
  }

  Future<void> _onInviteTap(TenantSearchItem tenant) async {
    final tourId = widget.tourId;
    if (tourId == null || tourId.isEmpty) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).inviteToTourMissingTourReference,
        type: ToastType.error,
      );
      return;
    }
    if (_invitingTenantId != null) return;

    setState(() => _invitingTenantId = tenant.id);
    try {
      final ok = await TourAndTaskServices.inviteGuestToTour(
        tourId: tourId,
        guestId: tenant.id,
      );
      if (!mounted) return;
      if (ok) {
        ShowAppMessage.showToast(
          '${tenant.displayName} invited to tour.',
          type: ToastType.success,
        );
        Navigator.pop(context, true);
      }
    } finally {
      if (mounted) setState(() => _invitingTenantId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).inviteToTourInviteGuest),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            32.verticalSpace,
            Text(
              AppLocalizations.of(context).inviteToTourFindExistingUserPrompt,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
            24.verticalSpace,
            Padding(
              padding: EdgeInsets.only(left: 4.w),
              child: Text(
                AppLocalizations.of(context).inviteToTourEmailOrPhoneLabel,
                style: AppTextStyleSU.regular16(AppColors.textSecondary),
              ),
            ),
            8.verticalSpace,
            AppTextField(
              controller: _searchController,
              onChanged: _onSearch,
              keyboardType: TextInputType.emailAddress,
              borderColor: AppColors.fieldBorderColor,
              focusedColor: AppColors.fieldBorderColor,
            ),
            24.verticalSpace,
            _buildResultsArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsArea() {
    if (_isSearching) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (!_hasSearched) {
      return _buildQrCodeOption();
    }
    if (_searchResults.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Text(
          AppLocalizations.of(context).inviteToTourNoUsersFound,
          style: AppTextStyleSU.regular16(AppColors.subTextColor),
        ),
      );
    }
    return _buildSearchResults();
  }

  Widget _buildQrCodeOption() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ScanQrView()),
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.string(_qrCodeSvg, height: 32.h, width: 32.w),
            12.horizontalSpace,
            Text(
              AppLocalizations.of(context).inviteToTourAddViaQrCode,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).inviteToTourSearchResult,
          style: AppTextStyleSU.regular16(AppColors.subTextColor),
        ),
        12.verticalSpace,
        ..._searchResults.map((tenant) {
          return Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: SearchResultItem(
              name: tenant.displayNameShort,
              imageUrl: tenant.profilePhoto,
              isVerified: tenant.isVerified,
              onInviteTap:
                  _invitingTenantId == null ? () => _onInviteTap(tenant) : null,
            ),
          );
        }),
      ],
    );
  }

  static const _qrCodeSvg =
      '''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.33333 15.9993H16V22.666M4.01333 15.9993H4M10.68 22.666H10.6667M16.0133 27.9993H16M28.0133 15.9993H28M4 22.666H6M20.6667 15.9993H23.3333M4 27.9993H10.6667M16 2.66602V10.666M23.4667 27.9993H25.8667C26.6134 27.9993 26.9868 27.9993 27.272 27.854C27.5229 27.7262 27.7268 27.5222 27.8547 27.2713C28 26.9861 28 26.6128 28 25.866V23.466C28 22.7193 28 22.3459 27.8547 22.0607C27.7268 21.8098 27.5229 21.6058 27.272 21.478C26.9868 21.3327 26.6134 21.3327 25.8667 21.3327H23.4667C22.7199 21.3327 22.3466 21.3327 22.0613 21.478C21.8105 21.6058 21.6065 21.8098 21.4787 22.0607C21.3333 22.3459 21.3333 22.7193 21.3333 23.466V25.866C21.3333 26.6128 21.3333 26.9861 21.4787 27.2713C21.6065 27.5222 21.8105 27.7262 22.0613 27.854C22.3466 27.9993 22.7199 27.9993 23.4667 27.9993ZM23.4667 10.666H25.8667C26.6134 10.666 26.9868 10.666 27.272 10.5207C27.5229 10.3929 27.7268 10.1889 27.8547 9.938C28 9.65279 28 9.27942 28 8.53268V6.13268C28 5.38595 28 5.01258 27.8547 4.72736C27.7268 4.47648 27.5229 4.2725 27.272 4.14467C26.9868 3.99935 26.6134 3.99935 25.8667 3.99935H23.4667C22.7199 3.99935 22.3466 3.99935 22.0613 4.14467C21.8105 4.2725 21.6065 4.47648 21.4787 4.72736C21.3333 5.01258 21.3333 5.38595 21.3333 6.13268V8.53268C21.3333 9.27942 21.3333 9.65279 21.4787 9.938C21.6065 10.1889 21.8105 10.3929 22.0613 10.5207C22.3466 10.666 22.7199 10.666 23.4667 10.666ZM6.13333 10.666H8.53333C9.28007 10.666 9.65344 10.666 9.93865 10.5207C10.1895 10.3929 10.3935 10.1889 10.5213 9.938C10.6667 9.65279 10.6667 9.27942 10.6667 8.53268V6.13268C10.6667 5.38595 10.6667 5.01258 10.5213 4.72736C10.3935 4.47648 10.1895 4.2725 9.93865 4.14467C9.65344 3.99935 9.28007 3.99935 8.53333 3.99935H6.13333C5.3866 3.99935 5.01323 3.99935 4.72801 4.14467C4.47713 4.2725 4.27316 4.47648 4.14532 4.72736C4 5.01258 4 5.38595 4 6.13268V8.53268C4 9.27942 4 9.65279 4.14532 9.938C4.27316 10.1889 4.47713 10.3929 4.72801 10.5207C5.01323 10.666 5.3866 10.666 6.13333 10.666Z" stroke="#001D3D" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
}
