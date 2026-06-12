import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:revun/api/api_service/chat_services.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:revun/app_pages/chat/cubit/contact_list/contact_list_cubit.dart';
import 'package:revun/app_pages/chat/cubit/contact_list/contact_list_state.dart';
import 'package:revun/app_pages/chat/model/contact_model.dart';
import 'package:revun/app_pages/chat/widgets/chat/channel_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class ContactListScreen extends StatelessWidget {
  const ContactListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ContactListCubit()..loadContacts(),
      child: const _ContactListScreenBody(),
    );
  }
}

class _ContactListScreenBody extends StatefulWidget {
  const _ContactListScreenBody();

  @override
  State<_ContactListScreenBody> createState() => _ContactListScreenBodyState();
}

class _ContactListScreenBodyState extends State<_ContactListScreenBody> {
  final TextEditingController _searchController = TextEditingController();
  bool _isCreatingChannel = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onContactTap(ContactModel contact) async {
    if (_isCreatingChannel) return;

    setState(() => _isCreatingChannel = true);

    try {
      final chatState = context.read<ChatCubit>().state;
      if (!chatState.isConnected || chatState.client == null) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatNotConnected,
        );
        return;
      }

      // Create or get one-to-one channel via backend API
      final response = await ChatService.getOrCreateOneToOneChannel(
        otherUserId: contact.id,
        otherUserType: 'user',
      );

      if (response == null || response.data == null) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatFailedToCreateChannel,
        );
        return;
      }

      final channelData = response.data!;

      // Use the stream channel ID to open the channel via Stream SDK
      final client = chatState.client!;
      final channel = client.channel(
        channelData.streamChannelType,
        id: channelData.channelId,
      );
      await channel.watch();

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => StreamChat(
                client: client,
                child: StreamChannel(
                  channel: channel,
                  child: const ChannelPage(),
                ),
              ),
        ),
      );
    } catch (e) {
      debugPrint('Failed to open chat: $e');
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatFailedToOpenChat,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCreatingChannel = false);
      }
    }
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
                            AppLocalizations.of(context).chatFailedToLoadContacts,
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
          ],
        ),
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
            ...state.favorites.map((contact) => _buildContactTile(contact)),
          ],
          ...state.groupedContacts.entries.map((entry) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(entry.key),
                ...entry.value.map((contact) => _buildContactTile(contact)),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActionItems() {
    return Column(
      children: [
        _buildActionTile(
          icon: Icons.person_add_outlined,
          title: AppLocalizations.of(context).chatNewContact,
          onTap: () {
            // TODO: Navigate to new contact screen
            NavigationService.navigateTo(AppRoutes.createContactScreen);
          },
        ),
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

  Widget _buildContactTile(ContactModel contact) {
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
          ],
        ),
      ),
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
