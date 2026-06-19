import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:revun/app_pages/chat/cubit/contact_list/contact_list_cubit.dart';
import 'package:revun/app_pages/chat/cubit/contact_list/contact_list_state.dart';
import 'package:revun/app_pages/chat/model/contact_model.dart';
import 'package:revun/app_pages/chat/utils/chat_navigator.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/reels/reel.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/services/chottu_link_service.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:share_plus/share_plus.dart';

class ContactListScreen extends StatelessWidget {
  /// When non-null, the screen runs in *share-reel* mode: contacts get
  /// checkboxes, an external share-apps panel shows while nothing is ticked,
  /// and a "Save & Next" CTA sends [shareReel] to every ticked contact. When
  /// null, it's the default single-pick chat flow (taps return the contact).
  final Reel? shareReel;

  const ContactListScreen({super.key, this.shareReel});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ContactListCubit()..loadContacts(),
      child: _ContactListScreenBody(shareReel: shareReel),
    );
  }
}

class _ContactListScreenBody extends StatefulWidget {
  final Reel? shareReel;

  const _ContactListScreenBody({this.shareReel});

  @override
  State<_ContactListScreenBody> createState() => _ContactListScreenBodyState();
}

class _ContactListScreenBodyState extends State<_ContactListScreenBody> {
  final TextEditingController _searchController = TextEditingController();

  /// Guards Save & Next while the reel is being sent (it does one network
  /// round-trip per contact) to block double-taps.
  bool _sending = false;

  bool get _isShareMode => widget.shareReel != null;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Share mode → tick/untick the contact. Chat mode → return the chosen
  /// contact to the caller; opening the chat is the caller's job (see
  /// ChatNavigator.openOneToOneChat).
  void _onContactTap(ContactModel contact) {
    if (_isShareMode) {
      context.read<ContactListCubit>().toggleSelection(contact.id);
    } else {
      Navigator.of(context).pop(contact);
    }
  }

  /// Send the reel to every ticked contact, then open the first chat.
  Future<void> _onSaveAndNext(List<ContactModel> selected) async {
    if (selected.isEmpty || _sending) return;
    setState(() => _sending = true);
    await ChatNavigator.shareReelToContacts(
      context,
      selected,
      widget.shareReel!,
    );
    if (mounted) setState(() => _sending = false);
  }

  /// Mints (or reuses) the Chottu deep link for this reel's property. Opening
  /// it routes into property details in-app via
  /// [ChottuLinkService.listenDeepLinks]. Returns null when the reel has no
  /// property to link to.
  Future<String?> _reelDeepLink() {
    final reel = widget.shareReel;
    final reelId = reel?.id;
    if (reelId == null || reelId.isEmpty) return Future.value(null);
    final property = reel?.property;
    final propertyId = property?.id;
    return ChottuLinkService.generateLink(
      path: 'reel/$reelId',
      // Carry the property so an open can fall back to property details.
      queryParams:
          (propertyId != null && propertyId.isNotEmpty)
              ? {'propertyId': propertyId}
              : null,
      socialTitle: property?.address,
      socialImageUrl: property?.thumbnailUrl ?? reel?.thumbnailUrl,
    );
  }

  /// Native OS share sheet (lists WhatsApp / Messages / Instagram etc.).
  /// Shares the Chottu deep link (not the raw video URL) so the recipient lands
  /// on the property in-app.
  void _shareViaApps() {
    // Capture the source rect before the async gap — iOS requires a non-zero
    // sharePositionOrigin for the share popover or SharePlus throws.
    final box = context.findRenderObject() as RenderBox?;
    // generateLink has its own internal timeout, so no .timeout here (it would
    // also crash: the underlying Future is non-null String).
    _reelDeepLink().then((link) {
      if (!mounted) return;
      // Fall back to the raw reel url so a tap is never silent.
      final shareUrl =
          (link != null && link.isNotEmpty) ? link : widget.shareReel?.url;
      if (shareUrl == null || shareUrl.isEmpty) return;
      final address = widget.shareReel?.property?.address;
      final text =
          (address != null && address.isNotEmpty)
              ? '${AppLocalizations.of(context).reelsSharePropertyPrefix} $address\n$shareUrl'
              : shareUrl;
      SharePlus.instance.share(
        ShareParams(
          text: text,
          sharePositionOrigin:
              box != null ? box.localToGlobal(Offset.zero) & box.size : null,
        ),
      );
    });
  }

  void _copyLink() {
    _reelDeepLink().then((link) {
      if (!mounted) return;
      final copyUrl =
          (link != null && link.isNotEmpty) ? link : widget.shareReel?.url;
      if (copyUrl == null || copyUrl.isEmpty) return;
      Clipboard.setData(ClipboardData(text: copyUrl));
      Fluttertoast.showToast(
        msg: AppLocalizations.of(context).reelsShareLinkCopied,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            Expanded(
              child: BlocBuilder<ContactListCubit, ContactListState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.status == ContactListStatus.error) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).chatFailedToLoadContacts,
                            style: AppTextStyleSU.medium14(
                              AppColors.secondaryText,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          ElevatedButton(
                            onPressed: () {
                              context.read<ContactListCubit>().loadContacts();
                            },
                            child: Text(AppLocalizations.of(context).retry),
                          ),
                        ],
                      ),
                    );
                  }

                  return _buildContactList(context, state);
                },
              ),
            ),
            if (_isShareMode)
              BlocBuilder<ContactListCubit, ContactListState>(
                buildWhen: (prev, curr) => prev.selectedIds != curr.selectedIds,
                builder: (context, state) {
                  return state.selectedIds.isEmpty
                      ? _buildSharePanel()
                      : _buildSaveAndNextBar(state.selectedContacts);
                },
              ),
          ],
        ),
      ),
    );
  }

  /// External share-apps row (Figma 1325-18023): shown while no contact is
  /// ticked. Brand buttons open the native share sheet; Copy link copies the
  /// reel URL.
  Widget _buildSharePanel() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.backButtonBorderColor)),
      ),
      padding: EdgeInsets.only(top: 12.h, bottom: 16.h),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            _shareAppButton(
              label: 'WhatsApp',
              // The PNG has ~15% transparent padding (green tile = 70% of the
              // frame), so it reads smaller than the edge-to-edge SVG siblings.
              // Scale ~1.42 (500/352) so the tile fills the box; the container's
              // antiAlias radius clip trims the scaled-out margin.
              child: Transform.scale(
                scale: 1.42,
                child: Image.asset(
                  ImagePath.shareWhatsApp,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              onTap: _shareViaApps,
            ),
            16.horizontalSpace,
            _shareAppButton(
              label: 'Messages',
              child: SvgPicture.asset(ImagePath.shareMessages),
              onTap: _shareViaApps,
            ),
            16.horizontalSpace,
            _shareAppButton(
              label: 'Instagram',
              child: Image.asset(
                ImagePath.shareInstagram,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
              onTap: _shareViaApps,
            ),
            16.horizontalSpace,
            _shareAppButton(
              label: AppLocalizations.of(context).reelsShareShareLabel,
              bordered: true,
              child: SvgPicture.string(
                '''<svg width="56" height="56" viewBox="0 0 56 56" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect x="0.5" y="0.5" width="55" height="55" rx="7.5" stroke="#F3F4F6"/>
<path d="M18.666 31.9998C17.4235 31.9998 16.8022 31.9998 16.3122 31.7968C15.6588 31.5262 15.1397 31.0071 14.869 30.3537C14.666 29.8636 14.666 29.2423 14.666 27.9998V18.9332C14.666 17.4397 14.666 16.693 14.9567 16.1225C15.2123 15.6208 15.6203 15.2128 16.122 14.9572C16.6925 14.6665 17.4392 14.6665 18.9327 14.6665H27.9993C29.2419 14.6665 29.8631 14.6665 30.3532 14.8695C31.0066 15.1401 31.5257 15.6593 31.7964 16.3127C31.9993 16.8027 31.9993 17.424 31.9993 18.6665M28.266 41.3332H37.066C38.5595 41.3332 39.3062 41.3332 39.8767 41.0425C40.3784 40.7869 40.7864 40.3789 41.042 39.8771C41.3327 39.3067 41.3327 38.56 41.3327 37.0665V28.2665C41.3327 26.773 41.3327 26.0263 41.042 25.4559C40.7864 24.9541 40.3784 24.5461 39.8767 24.2905C39.3062 23.9998 38.5595 23.9998 37.066 23.9998H28.266C26.7725 23.9998 26.0258 23.9998 25.4554 24.2905C24.9536 24.5461 24.5457 24.9541 24.29 25.4559C23.9993 26.0263 23.9993 26.773 23.9993 28.2665V37.0665C23.9993 38.56 23.9993 39.3067 24.29 39.8771C24.5457 40.3789 24.9536 40.7869 25.4554 41.0425C26.0258 41.3332 26.7725 41.3332 28.266 41.3332Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
              onTap: _shareViaApps,
            ),
            16.horizontalSpace,
            _shareAppButton(
              label: AppLocalizations.of(context).reelsShareCopyLink,
              bordered: true,
              child: SvgPicture.string(
                '''<svg width="56" height="56" viewBox="0 0 56 56" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect x="0.5" y="0.5" width="55" height="55" rx="7.5" stroke="#F3F4F6"/>
<path d="M18.666 31.9998C17.4235 31.9998 16.8022 31.9998 16.3122 31.7968C15.6588 31.5262 15.1397 31.0071 14.869 30.3537C14.666 29.8636 14.666 29.2423 14.666 27.9998V18.9332C14.666 17.4397 14.666 16.693 14.9567 16.1225C15.2123 15.6208 15.6203 15.2128 16.122 14.9572C16.6925 14.6665 17.4392 14.6665 18.9327 14.6665H27.9993C29.2419 14.6665 29.8631 14.6665 30.3532 14.8695C31.0066 15.1401 31.5257 15.6593 31.7964 16.3127C31.9993 16.8027 31.9993 17.424 31.9993 18.6665M28.266 41.3332H37.066C38.5595 41.3332 39.3062 41.3332 39.8767 41.0425C40.3784 40.7869 40.7864 40.3789 41.042 39.8771C41.3327 39.3067 41.3327 38.56 41.3327 37.0665V28.2665C41.3327 26.773 41.3327 26.0263 41.042 25.4559C40.7864 24.9541 40.3784 24.5461 39.8767 24.2905C39.3062 23.9998 38.5595 23.9998 37.066 23.9998H28.266C26.7725 23.9998 26.0258 23.9998 25.4554 24.2905C24.9536 24.5461 24.5457 24.9541 24.29 25.4559C23.9993 26.0263 23.9993 26.773 23.9993 28.2665V37.0665C23.9993 38.56 23.9993 39.3067 24.29 39.8771C24.5457 40.3789 24.9536 40.7869 25.4554 41.0425C26.0258 41.3332 26.7725 41.3332 28.266 41.3332Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
              onTap: _copyLink,
            ),
          ],
        ),
      ),
    );
  }

  Widget _shareAppButton({
    required String label,
    required Widget child,
    required VoidCallback onTap,
    bool bordered = false,
  }) {
    return GestureDetector(
      // Opaque so the whole button (icon box + gap + label) is tappable, not
      // just the painted logo/text pixels — transparent areas swallow taps
      // otherwise, so onTap appears dead.
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border:
                  bordered
                      ? Border.all(color: AppColors.backButtonBorderColor)
                      : null,
            ),
            child: child,
          ),
          8.verticalSpace,
          Text(label, style: AppTextStyleSU.regular12(AppColors.primaryText)),
        ],
      ),
    );
  }

  /// Navy "Save & Next" CTA shown once at least one contact is ticked.
  Widget _buildSaveAndNextBar(List<ContactModel> selected) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
      child: AppCommonButton(
        width: getScreenWidth() - 32,
        text: AppLocalizations.of(context).reelsShareSaveAndNext,
        onPressed: () => _onSaveAndNext(selected),
        isLoading: _sending,
        backgroundColor: AppColors.primaryColor,
        borderColor: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(16.r),
        fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
        height: 56.h,
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Icon(
              Icons.arrow_back_ios,
              size: 20.r,
              color: AppColors.primaryColor,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Container(
              height: 40.h,
              decoration: BoxDecoration(
                color: AppColors.searchFieldBGColor,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  context.read<ContactListCubit>().searchContacts(value);
                },
                style: AppTextStyleSU.regular14(AppColors.primaryText),
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).search,
                  hintStyle: AppTextStyleSU.regular14(AppColors.secondaryText),
                  prefixIcon: Icon(
                    Icons.search,
                    size: 20.r,
                    color: AppColors.secondaryText,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactList(BuildContext context, ContactListState state) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildActionItems(),
          if (state.favorites.isNotEmpty) ...[
            _buildSectionHeader(AppLocalizations.of(context).chatFavorites),
            ...state.favorites.map(
              (contact) => _buildContactTile(
                contact,
                state.selectedIds.contains(contact.id),
              ),
            ),
          ],
          ...state.groupedContacts.entries.map((entry) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(entry.key),
                ...entry.value.map(
                  (contact) => _buildContactTile(
                    contact,
                    state.selectedIds.contains(contact.id),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActionItems() {
    final newContactTile = _buildActionTile(
      icon: Icons.person_add_outlined,
      title: AppLocalizations.of(context).chatNewContact,
      onTap: () {
        NavigationService.navigateTo(AppRoutes.createContactScreen);
      },
    );
    // Share-reel flow shows only "New contact" (Figma 1325-17817 / 18051).
    if (_isShareMode) return newContactTile;
    return Column(
      children: [
        newContactTile,
        _buildActionTile(
          icon: Icons.group_add_outlined,
          title: AppLocalizations.of(context).chatCreateGroupChat,
          onTap: () {
            // TODO: Navigate to create group screen
          },
        ),
        _buildActionTile(
          icon: Icons.calendar_today_outlined,
          title: AppLocalizations.of(context).chatScheduleMeeting,
          onTap: () {
            // TODO: Navigate to schedule meeting screen
          },
        ),
        _buildActionTile(
          icon: Icons.dialpad,
          title: AppLocalizations.of(context).chatCallANumber,
          onTap: () {
            NavigationService.navigateTo(AppRoutes.dialerScreen);
          },
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Icon(icon, size: 24.r, color: AppColors.primaryColor),
            SizedBox(width: 16.w),
            Text(title, style: AppTextStyleSU.regular16(AppColors.primaryText)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 16.w, top: 16.h, bottom: 8.h),
      child: Text(
        title,
        style: AppTextStyleSU.semiBold14(AppColors.secondaryText),
      ),
    );
  }

  Widget _buildContactTile(ContactModel contact, bool selected) {
    return InkWell(
      onTap: () => _onContactTap(contact),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          children: [
            _buildAvatar(contact),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                contact.name,
                style: AppTextStyleSU.medium16(AppColors.primaryText),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (_isShareMode) _buildCheckbox(selected),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckbox(bool selected) {
    return Container(
      width: 24.r,
      height: 24.r,
      decoration: BoxDecoration(
        color: selected ? AppColors.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(
          color:
              selected ? AppColors.primaryColor : AppColors.activeBorderColor,
          width: 1.5,
        ),
      ),
      child:
          selected
              ? Icon(Icons.check, size: 16.sp, color: AppColors.textWhiteColor)
              : null,
    );
  }

  Widget _buildAvatar(ContactModel contact) {
    return ClipOval(
      child: SizedBox(
        width: 40.r,
        height: 40.r,
        child:
            contact.avatarUrl != null
                ? CachedNetworkImage(
                  imageUrl: contact.avatarUrl!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => _buildInitialsAvatar(contact),
                  errorWidget:
                      (context, url, error) => _buildInitialsAvatar(contact),
                )
                : _buildInitialsAvatar(contact),
      ),
    );
  }

  Widget _buildInitialsAvatar(ContactModel contact) {
    return Container(
      width: 40.r,
      height: 40.r,
      decoration: BoxDecoration(
        color: AppColors.searchFieldBGColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        contact.initials,
        style: AppTextStyleSU.semiBold14(AppColors.primaryColor),
      ),
    );
  }
}
