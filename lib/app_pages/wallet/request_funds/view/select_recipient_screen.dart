import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/invite_to_tour/scan_qr_view.dart';
import 'package:revun/app_pages/wallet/request_funds/models/request_recipient.dart';
import 'package:revun/app_pages/wallet/request_funds/view/request_funds_screen.dart';
import 'package:revun/app_pages/wallet/request_funds/widgets/invite_and_send_funds_dialog.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class SelectRecipientScreen extends StatefulWidget {
  final RecipientFlowMode mode;

  const SelectRecipientScreen({
    super.key,
    this.mode = RecipientFlowMode.request,
  });

  @override
  State<SelectRecipientScreen> createState() => _SelectRecipientScreenState();
}

class _SelectRecipientScreenState extends State<SelectRecipientScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String _query = '';

  static const List<RequestRecipient> _allContacts = [
    RequestRecipient(
      id: '41be36a9-4faf-497f-a219-a89e0a78b9d7',
      name: 'Mark A',
      avatarUrl: ImagePath.profileImage1,
      isRoommate: true,
      isFavorite: true,
    ),
    RequestRecipient(
      id: 'user_bella_f',
      name: 'Bella F',
      avatarUrl: 'https://i.pravatar.cc/100?u=bella_f',
      isRoommate: true,
      isFavorite: true,
    ),
    RequestRecipient(
      id: 'user_aiden_o',
      name: 'Aiden O',
      avatarUrl: 'https://i.pravatar.cc/100?u=aiden_o',
    ),
    RequestRecipient(
      id: 'user_amelia_w_2',
      name: 'Amelia W',
      avatarUrl: 'https://i.pravatar.cc/100?u=amelia_w_2',
    ),
    RequestRecipient(
      id: 'user_asher_s',
      name: 'Asher S',
      avatarUrl: 'https://i.pravatar.cc/100?u=asher_s',
    ),
    RequestRecipient(
      id: 'user_benny_t',
      name: 'Benny T',
      avatarUrl: 'https://i.pravatar.cc/100?u=benny_t',
    ),
    RequestRecipient(
      id: 'user_bella_f_2',
      name: 'Bella F',
      avatarUrl: 'https://i.pravatar.cc/100?u=bella_f_2',
    ),
    RequestRecipient(
      id: 'user_carlos_g',
      name: 'Carlos G',
      avatarUrl: 'https://i.pravatar.cc/100?u=carlos_g',
    ),
    RequestRecipient(
      id: 'user_diana_p',
      name: 'Diana P',
      avatarUrl: 'https://i.pravatar.cc/100?u=diana_p',
    ),
    RequestRecipient(
      id: 'user_ethan_k',
      name: 'Ethan K',
      avatarUrl: 'https://i.pravatar.cc/100?u=ethan_k',
    ),
  ];

  static const List<RequestRecipient> _inviteContacts = [
    RequestRecipient(
      id: '41be36a9-4faf-497f-a219-a89e0a78b9d7',
      name: 'Carter G',
      isInviteContact: true,
    ),
    RequestRecipient(
      id: 'invite_chloe_m',
      name: 'Chloe M',
      isInviteContact: true,
    ),
    RequestRecipient(
      id: 'invite_caleb_h',
      name: 'Caleb H',
      isInviteContact: true,
    ),
    RequestRecipient(
      id: 'invite_cohen_z',
      name: 'Cohen Z',
      isInviteContact: true,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<RequestRecipient> get _roommates =>
      _allContacts.where((c) => c.isRoommate).toList();

  List<RequestRecipient> get _favorites =>
      _allContacts.where((c) => c.isFavorite).toList();

  List<RequestRecipient> get _filteredContacts {
    final base =
        _allContacts.where((c) => !c.isRoommate && !c.isFavorite).toList();
    if (_query.isEmpty) return base;
    final q = _query.toLowerCase();
    return base.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  Map<String, List<RequestRecipient>> get _grouped {
    final map = <String, List<RequestRecipient>>{};
    for (final c in _filteredContacts) {
      final letter = c.name.isNotEmpty ? c.name[0].toUpperCase() : '#';
      map.putIfAbsent(letter, () => []).add(c);
    }
    final sorted = Map.fromEntries(
      map.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
    return sorted;
  }

  void _pick(RequestRecipient r) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RequestFundsScreen(recipient: r, mode: widget.mode),
      ),
    );
  }

  List<RequestRecipient> get _filteredInviteContacts {
    if (_query.isEmpty) return _inviteContacts;
    final q = _query.toLowerCase();
    return _inviteContacts
        .where((c) => c.name.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _onInviteTap(RequestRecipient r) async {
    final result = await InviteAndSendFundsDialog.show(
      context,
      contactName: r.name,
    );
    if (result == null || !mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) => RequestFundsScreen(
              recipient: r,
              mode: RecipientFlowMode.send,
              isInvitee: true,
              autoPay: result.autoPay,
            ),
      ),
    );
  }

  void _openScanQr() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => ScanQrView(
              onDetected: (scannerContext, _) {
                final scanned =
                    _allContacts.isNotEmpty ? _allContacts.first : null;
                Navigator.of(scannerContext).pop();
                if (scanned == null || !mounted) return;
                _pick(scanned);
              },
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        elevation: 0,
        leadingWidth: 56.w,
        leading: IconButton(
          icon: Padding(
            padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
            child: SvgPicture.asset(
              ImagePath.backThemeIcon,
              height: 40.h,
              width: 40.w,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: _buildSearchField(),
        titleSpacing: 0,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 24.h),
        children: [
          Text(
            AppLocalizations.of(context).selectRecipientTitle,
            style: AppTextStyleSU.semiBold20(AppColors.primaryText),
          ),
          8.verticalSpace,
          Text(
            widget.mode == RecipientFlowMode.send
                ? AppLocalizations.of(context).selectRecipientSendSubtitle
                : AppLocalizations.of(context).selectRecipientRequestSubtitle,
            style: AppTextStyleSU.regular16(AppColors.secondaryText),
          ),
          12.verticalSpace,
          _quickRow(
            icon:
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12 15.5H7.5C6.10444 15.5 5.40665 15.5 4.83886 15.6722C3.56045 16.06 2.56004 17.0605 2.17224 18.3389C2 18.9067 2 19.6044 2 21M19 21V15M16 18H22M14.5 7.5C14.5 9.98528 12.4853 12 10 12C7.51472 12 5.5 9.98528 5.5 7.5C5.5 5.01472 7.51472 3 10 3C12.4853 3 14.5 5.01472 14.5 7.5Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
            label: AppLocalizations.of(context).selectRecipientNewContact,
            onTap: () {},
          ),
          4.verticalSpace,
          _quickRow(
            icon:
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7 12H12V17M3.01 12H3M8.01 17H8M12.01 21H12M21.01 12H21M3 17H4.5M15.5 12H17.5M3 21H8M12 2V8M17.6 21H19.4C19.9601 21 20.2401 21 20.454 20.891C20.6422 20.7951 20.7951 20.6422 20.891 20.454C21 20.2401 21 19.9601 21 19.4V17.6C21 17.0399 21 16.7599 20.891 16.546C20.7951 16.3578 20.6422 16.2049 20.454 16.109C20.2401 16 19.9601 16 19.4 16H17.6C17.0399 16 16.7599 16 16.546 16.109C16.3578 16.2049 16.2049 16.3578 16.109 16.546C16 16.7599 16 17.0399 16 17.6V19.4C16 19.9601 16 20.2401 16.109 20.454C16.2049 20.6422 16.3578 20.7951 16.546 20.891C16.7599 21 17.0399 21 17.6 21ZM17.6 8H19.4C19.9601 8 20.2401 8 20.454 7.89101C20.6422 7.79513 20.7951 7.64215 20.891 7.45399C21 7.24008 21 6.96005 21 6.4V4.6C21 4.03995 21 3.75992 20.891 3.54601C20.7951 3.35785 20.6422 3.20487 20.454 3.10899C20.2401 3 19.9601 3 19.4 3H17.6C17.0399 3 16.7599 3 16.546 3.10899C16.3578 3.20487 16.2049 3.35785 16.109 3.54601C16 3.75992 16 4.03995 16 4.6V6.4C16 6.96005 16 7.24008 16.109 7.45399C16.2049 7.64215 16.3578 7.79513 16.546 7.89101C16.7599 8 17.0399 8 17.6 8ZM4.6 8H6.4C6.96005 8 7.24008 8 7.45399 7.89101C7.64215 7.79513 7.79513 7.64215 7.89101 7.45399C8 7.24008 8 6.96005 8 6.4V4.6C8 4.03995 8 3.75992 7.89101 3.54601C7.79513 3.35785 7.64215 3.20487 7.45399 3.10899C7.24008 3 6.96005 3 6.4 3H4.6C4.03995 3 3.75992 3 3.54601 3.10899C3.35785 3.20487 3.20487 3.35785 3.10899 3.54601C3 3.75992 3 4.03995 3 4.6V6.4C3 6.96005 3 7.24008 3.10899 7.45399C3.20487 7.64215 3.35785 7.79513 3.54601 7.89101C3.75992 8 4.03995 8 4.6 8Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
            label: AppLocalizations.of(context).selectRecipientScanQr,
            onTap: _openScanQr,
          ),
          24.verticalSpace,
          if (_roommates.isNotEmpty) ...[
            Text(
              AppLocalizations.of(context).selectRecipientRoommates,
              style: AppTextStyleSU.semiBold16(AppColors.secondaryText),
            ),
            12.verticalSpace,
            Wrap(
              spacing: 12.w,
              runSpacing: 12.h,
              children: _roommates.map(_roommateChip).toList(),
            ),
            24.verticalSpace,
          ],
          if (_favorites.isNotEmpty) ...[
            Text(
              AppLocalizations.of(context).selectRecipientFavorites,
              style: AppTextStyleSU.semiBold16(AppColors.secondaryText),
            ),
            8.verticalSpace,
            ..._favorites.map(_contactTile),
            16.verticalSpace,
          ],
          ..._grouped.entries.expand(
            (e) => [
              Padding(
                padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
                child: Text(
                  e.key,
                  style: AppTextStyleSU.semiBold16(AppColors.secondaryText),
                ),
              ),
              ...e.value.map(_contactTile),
            ],
          ),
          if (_filteredInviteContacts.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.only(top: 20.h, bottom: 4.h),
              child: Text(
                AppLocalizations.of(context).selectRecipientInviteContacts,
                style: AppTextStyleSU.semiBold16(AppColors.secondaryText),
              ),
            ),
            ..._filteredInviteContacts.map(_inviteContactTile),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchField() => Container(
    height: 40.h,
    margin: EdgeInsets.only(right: 16.w),
    padding: EdgeInsets.symmetric(horizontal: 14.w),
    decoration: BoxDecoration(
      color: AppColors.selectedBGColor,
      borderRadius: BorderRadius.circular(40.r),
    ),
    child: Row(
      children: [
        SvgPicture.string(
          '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17 17L11.6667 11.6667M1 7.22222C1 8.03934 1.16094 8.84845 1.47364 9.60336C1.78633 10.3583 2.24466 11.0442 2.82245 11.622C3.40023 12.1998 4.08617 12.6581 4.84108 12.9708C5.596 13.2835 6.40511 13.4444 7.22222 13.4444C8.03934 13.4444 8.84845 13.2835 9.60336 12.9708C10.3583 12.6581 11.0442 12.1998 11.622 11.622C12.1998 11.0442 12.6581 10.3583 12.9708 9.60336C13.2835 8.84845 13.4444 8.03934 13.4444 7.22222C13.4444 6.40511 13.2835 5.596 12.9708 4.84108C12.6581 4.08617 12.1998 3.40023 11.622 2.82245C11.0442 2.24466 10.3583 1.78633 9.60336 1.47364C8.84845 1.16094 8.03934 1 7.22222 1C6.40511 1 5.596 1.16094 4.84108 1.47364C4.08617 1.78633 3.40023 2.24466 2.82245 2.82245C2.24466 3.40023 1.78633 4.08617 1.47364 4.84108C1.16094 5.596 1 6.40511 1 7.22222Z" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
        ),
        8.horizontalSpace,
        Expanded(
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocus,
            onChanged: (v) => setState(() => _query = v),
            style: AppTextStyleSU.regular16(AppColors.primaryText),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).search,
              hintStyle: AppTextStyleSU.regular16(AppColors.subTextColor),
              border: InputBorder.none,
              isCollapsed: true,
              contentPadding: EdgeInsets.symmetric(vertical: 10.h),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _quickRow({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Container(
              width: 40.w,
              alignment: Alignment.center,
              child: SvgPicture.string(icon),
            ),
            8.horizontalSpace,
            Text(label, style: AppTextStyleSU.regular18(AppColors.primaryText)),
          ],
        ),
      ),
    );
  }

  Widget _roommateChip(RequestRecipient r) => GestureDetector(
    onTap: () => _pick(r),
    child: Container(
      padding: EdgeInsets.fromLTRB(8.w, 8.h, 16.w, 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40.r),
        border: Border.all(color: AppColors.fieldBorderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _avatar(r, size: 32),
          8.horizontalSpace,
          Text(r.name, style: AppTextStyleSU.regular18(AppColors.primaryText)),
        ],
      ),
    ),
  );

  Widget _inviteContactTile(RequestRecipient r) => Padding(
    padding: EdgeInsets.symmetric(vertical: 8.h),
    child: Row(
      children: [
        Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            color: AppColors.selectedBGColor,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.person_outline,
            color: AppColors.subTextColor,
            size: 24.r,
          ),
        ),
        12.horizontalSpace,
        Expanded(
          child: Text(
            r.name,
            style: AppTextStyleSU.regular16(AppColors.primaryText),
          ),
        ),
        InkWell(
          onTap: () => _onInviteTap(r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
            child: Text(
              AppLocalizations.of(context).selectRecipientInvite,
              style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _contactTile(RequestRecipient r) => InkWell(
    onTap: () => _pick(r),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          _avatar(r, size: 40),
          16.horizontalSpace,
          Expanded(
            child: Text(
              r.name,
              style: AppTextStyleSU.regular18(AppColors.primaryText),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _avatar(RequestRecipient r, {required double size}) => Container(
    width: size.w,
    height: size.w,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.backButtonBGColor,
    ),
    clipBehavior: Clip.antiAlias,
    child:
        r.avatarUrl != null
            ? r.avatarUrl?.contains("http") == true
                ? Image.network(
                  r.avatarUrl!,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) => Icon(
                        Icons.person,
                        color: AppColors.subTextColor,
                        size: (size * 0.55).r,
                      ),
                )
                : Container(
                  height: 120.h,
                  width: 120.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage(ImagePath.profileImage1),
                      fit: BoxFit.cover,
                    ),
                  ),
                )
            : Icon(
              Icons.person,
              color: AppColors.subTextColor,
              size: (size * 0.55).r,
            ),
  );
}
