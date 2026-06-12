import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:revun/app_pages/chat/cubit/audio_call/audio_call_state.dart';
import 'package:revun/app_pages/chat/cubit/incoming_call/incoming_call_cubit.dart';
import 'package:revun/app_pages/chat/cubit/incoming_call/incoming_call_state.dart';
import 'package:revun/app_pages/chat/utils.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart' as stream_video;

import 'package:revun/api/api_service/tour_and_task_services.dart';
import 'package:revun/models/tour_and_task/agent_report_model.dart';

import '../video_call/video_call_screen.dart';
import 'custom_message_input.dart';
import 'custom_message_widget.dart';
import 'dialogs/block_user_dialog.dart';
import 'dialogs/delete_chat_dialog.dart';
import 'dialogs/mute_notification_dialog.dart';
import 'dialogs/report_message_page.dart';
import 'dialogs/report_user_page.dart';
import 'swipeable_message_wrapper.dart';

class ChannelPage extends StatefulWidget {
  const ChannelPage({super.key});

  @override
  State<ChannelPage> createState() => _ChannelPageState();
}

class _ChannelPageState extends State<ChannelPage> {
  bool _isSearching = false;
  String _searchQuery = '';
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _inputFocusNode = FocusNode();
  Message? _quotedMessage;
  Message? _editingMessage;

  bool _isBlocked = false;

  // Multi-select state
  bool _isSelectionMode = false;
  final Set<String> _selectedMessageIds = {};
  final List<Message> _selectedMessages = [];

  void _enterSelectionMode(Message message) {
    setState(() {
      _isSelectionMode = true;
      _selectedMessageIds.add(message.id);
      _selectedMessages.add(message);
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedMessageIds.clear();
      _selectedMessages.clear();
    });
  }

  void _toggleMessageSelection(Message message) {
    setState(() {
      if (_selectedMessageIds.contains(message.id)) {
        _selectedMessageIds.remove(message.id);
        _selectedMessages.removeWhere((m) => m.id == message.id);
        if (_selectedMessageIds.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedMessageIds.add(message.id);
        _selectedMessages.add(message);
      }
    });
  }

  void _setQuotedMessage(Message message) {
    setState(() => _quotedMessage = message);
    _inputFocusNode.requestFocus();
  }

  void _clearQuotedMessage() {
    setState(() => _quotedMessage = null);
  }

  void _startEditing(Message message) {
    setState(() {
      _editingMessage = message;
      _quotedMessage = null;
    });
    _inputFocusNode.requestFocus();
  }

  void _clearEditing() {
    setState(() => _editingMessage = null);
  }

  void _startSearch() {
    setState(() => _isSearching = true);
    _searchFocusNode.requestFocus();
  }

  void _muteDialog() async {
    final channel = StreamChannel.of(context).channel;

    if (channel.isMuted) {
      try {
        await channel.unmute();
        if (mounted) {
          Fluttertoast.showToast(
            msg: AppLocalizations.of(context).chatChannelUnmuted,
          );
        }
      } catch (e) {
        if (mounted) {
          Fluttertoast.showToast(
            msg: AppLocalizations.of(context).chatFailedToUnmuteChannel,
          );
        }
      }
      return;
    }

    final result = await showDialog<MuteDuration>(
      context: context,
      builder: (context) => const MuteNotificationDialog(),
    );

    if (result == null) return;

    try {
      await channel.mute(expiration: result.duration);
      if (mounted) {
        Fluttertoast.showToast(
          msg:
              result == MuteDuration.forever
                  ? AppLocalizations.of(context).chatChannelMuted
                  : 'Channel muted for ${result.label}',
        );
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatFailedToMuteChannel,
        );
      }
    }
  }

  void _deleteChatDialog() async {
    final result = await showDialog<DeleteChatResult>(
      context: context,
      builder: (context) => const DeleteChatDialog(),
    );

    if (result == null) return;

    final channel = StreamChannel.of(context).channel;

    try {
      await channel.hide(clearHistory: true);
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatChatDeleted,
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatFailedToDeleteChat,
        );
      }
    }
  }

  void _initBlockState() {
    final client = StreamChat.of(context).client;
    final currentUser = client.state.currentUser;
    final channel = StreamChannel.of(context).channel;
    final otherMembers =
        channel.state?.members
            .where((m) => m.userId != currentUser?.id)
            .toList() ??
        [];
    if (otherMembers.isEmpty) return;

    final otherUserId = otherMembers.first.userId!;

    // Phase 1: Instant check from cached blocked_user_ids
    final blockedIds = currentUser?.blockedUserIds ?? [];
    if (blockedIds.contains(otherUserId)) {
      setState(() => _isBlocked = true);
    }

    // Phase 2: Async verification from server
    _verifyBlockStatus(client, otherUserId);
  }

  Future<void> _verifyBlockStatus(
    StreamChatClient client,
    String otherUserId,
  ) async {
    try {
      await client.queryBlockedUsers();
      if (!mounted) return;
      final blockedIds = client.state.currentUser?.blockedUserIds ?? [];
      final isBlocked = blockedIds.contains(otherUserId);
      if (isBlocked != _isBlocked) {
        setState(() => _isBlocked = isBlocked);
      }
    } catch (_) {}
  }

  void _blockUserDialog(String displayName, String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => BlockUserDialog(userName: displayName),
    );

    if (confirmed != true) return;

    final client = StreamChat.of(context).client;

    // Update UI first so StreamMessageListView is removed before
    // the server hides the channel (prevents null state crash).
    setState(() => _isBlocked = true);

    // Fire and forget — block silently without waiting for the server
    // response on this page. The channel list will pick up the change.
    client
        .blockUser(userId)
        .then((_) async {
          try {
            await client.queryBlockedUsers();
          } catch (_) {}
        })
        .catchError((e) {
          if (mounted) {
            setState(() => _isBlocked = false);
            Fluttertoast.showToast(
              msg: AppLocalizations.of(context).chatFailedToBlockUser,
            );
          }
        });

    Fluttertoast.showToast(msg: 'You blocked $displayName');
  }

  void _unblockUser(String userId, String displayName) async {
    final client = StreamChat.of(context).client;

    try {
      await client.unblockUser(userId);
      // Refresh blocked user data to ensure consistency
      try {
        await client.queryBlockedUsers();
      } catch (_) {}
      if (mounted) {
        setState(() => _isBlocked = false);
        Fluttertoast.showToast(msg: 'You unblocked $displayName');
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatFailedToUnblockUser,
        );
      }
    }
  }

  void _reportUser(String displayName, String userId) async {
    final result = await Navigator.push<ReportUserResult>(
      context,
      MaterialPageRoute(builder: (_) => ReportUserPage(userName: displayName)),
    );

    if (result == null) return;

    final client = StreamChat.of(context).client;

    try {
      await Future.wait([
        client.flagUser(userId),
        TourAndTaskServices.submitAgentReport(
          AgentReportModel(
            agentId: userId,
            tourId: null,
            type: "AGENT",
            reason: result.reason,
            description: result.additionalInfo,
          ),
        ),
      ]);

      if (result.blockUser) {
        setState(() => _isBlocked = true);
        client
            .blockUser(userId)
            .then((_) async {
              try {
                await client.queryBlockedUsers();
              } catch (_) {}
            })
            .catchError((e) {
              if (mounted) {
                setState(() => _isBlocked = false);
                Fluttertoast.showToast(
                  msg: AppLocalizations.of(context).chatFailedToBlockUser,
                );
              }
            });
      }

      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatReportSubmitted,
        );
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatFailedToSubmitReport,
        );
      }
    }
  }

  void _reportMessages(List<Message> messages) async {
    // Build preview text from selected messages
    final previewText = messages
        .where((m) => m.text?.isNotEmpty == true)
        .map((m) => m.text!)
        .join('\n');

    final result = await Navigator.push<ReportMessageResult>(
      context,
      MaterialPageRoute(
        builder:
            (_) => ReportMessagePage(
              messageText:
                  previewText.isNotEmpty
                      ? previewText
                      : AppLocalizations.of(context).chatAttachmentMessage,
            ),
      ),
    );

    if (result == null) return;

    final client = StreamChat.of(context).client;

    try {
      for (final message in messages) {
        await client.flagMessage(message.id);
      }

      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatReportSubmitted,
        );
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: AppLocalizations.of(context).chatFailedToSubmitReport,
        );
      }
    }
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final channel = StreamChannel.of(context).channel;
      channel.markRead();
      _initBlockState();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final channel = StreamChannel.of(context).channel;
    final currentUser = StreamChat.of(context).currentUser;

    final otherMembers =
        channel.state?.members
            .where((m) => m.userId != currentUser?.id)
            .toList() ??
        [];

    final displayName = _getDisplayName(channel, otherMembers);
    final avatarUrl = _getAvatarUrl(channel, otherMembers);

    final isEditing = _editingMessage != null;

    return Scaffold(
      backgroundColor: isEditing ? AppColors.selectedBGColor : Colors.white,
      appBar:
          _isSelectionMode
              ? _buildSelectionAppBar(context)
              : _isSearching
              ? _buildSearchAppBar()
              : _editingMessage != null
              ? _buildEditAppBar()
              : _buildAppBar(context),
      body: Column(
        children: [
          BlocBuilder<IncomingCallCubit, IncomingCallState>(
            builder: (context, incomingCallState) {
              if (incomingCallState.hasActiveCall) {
                return _buildActiveCallBanner(context, incomingCallState);
              }
              if (incomingCallState.hasIncomingCall) {
                return _buildIncomingCallBanner(context);
              }
              return const SizedBox.shrink();
            },
          ),
          Expanded(
            child: StreamMessageListView(
              showFloatingDateDivider: false,
              messageBuilder: (context, details, messages, defaultMessage) {
                // Find the most recent message sent by the current user.
                String? lastSentId;
                for (final m in messages) {
                  if (m.user?.id == currentUser?.id) {
                    lastSentId = m.id;
                    break;
                  }
                }

                final messageWidget = CustomMessageWidget(
                  message: details.message,
                  isMyMessage: details.isMyMessage,
                  isLastUser: details.isLastUser,
                  isNextUser: details.isNextUser,
                  isLastSentMessage: details.message.id == lastSentId,
                  searchQuery: _searchQuery,
                  isSelectionMode: _isSelectionMode,
                  isSelected: _selectedMessageIds.contains(details.message.id),
                  isBeingEdited: _editingMessage?.id == details.message.id,
                  isEditingMode: _editingMessage != null,
                  onTap:
                      _isSelectionMode
                          ? () => _toggleMessageSelection(details.message)
                          : null,
                  onLongPress:
                      _isSelectionMode
                          ? () => _toggleMessageSelection(details.message)
                          : () => _enterSelectionMode(details.message),
                  onEventsTap:
                      (attachment) => _handleEventsTap(context, attachment),
                  onMeetingTap:
                      (attachment) => _handleMeetingTap(context, attachment),
                  onPaymentTap:
                      (attachment) => _handlePaymentTap(context, attachment),
                  onLocationTap:
                      (attachment) => _handleLocationTap(context, attachment),
                  onDocumentTap:
                      (attachment) => _handleDocumentTap(context, attachment),
                );

                if (_isSelectionMode) {
                  return messageWidget;
                }

                return SwipeableMessageWrapper(
                  message: details.message,
                  isMyMessage: details.isMyMessage,
                  onReplyTriggered: _setQuotedMessage,
                  child: messageWidget,
                );
              },
              dateDividerBuilder: (date) {
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                final messageDate = DateTime(date.year, date.month, date.day);
                final diff = today.difference(messageDate).inDays;

                String label;
                if (diff == 0) {
                  label = 'Today';
                } else if (diff == 1) {
                  label = 'Yesterday';
                } else {
                  const weekdays = [
                    'Mon',
                    'Tue',
                    'Wed',
                    'Thu',
                    'Fri',
                    'Sat',
                    'Sun',
                  ];
                  const months = [
                    'Jan',
                    'Feb',
                    'Mar',
                    'Apr',
                    'May',
                    'Jun',
                    'Jul',
                    'Aug',
                    'Sep',
                    'Oct',
                    'Nov',
                    'Dec',
                  ];
                  final weekday = weekdays[date.weekday - 1];
                  final month = months[date.month - 1];
                  label = '$weekday, $month ${date.day}';
                }

                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Center(
                    child: Text(
                      label,
                      style: AppTextStyleSU.regular13(AppColors.secondaryText),
                    ),
                  ),
                );
              },
              unreadMessagesSeparatorBuilder: (context, unreadCount) {
                // TODO: Implement unread messages separator builder
                return SizedBox();
              },
              showUnreadCountOnScrollToBottom: true,
              showUnreadIndicator: false,
              emptyBuilder: (context) {
                return _buildEmptyState(
                  context,
                  channel,
                  displayName,
                  avatarUrl,
                );
              },
            ),
          ),
          if (_isSelectionMode)
            _buildSelectionBottomBar()
          else if (_isBlocked)
            _buildBlockedBar(displayName, otherMembers)
          else
            CustomMessageInput(
              focusNode: _inputFocusNode,
              quotedMessage: _quotedMessage,
              onClearQuotedMessage: _clearQuotedMessage,
              editingMessage: _editingMessage,
              onClearEditingMessage: _clearEditing,
            ),
        ],
      ),
    );
  }

  /// Shows message actions bottom sheet with proper StreamChat context
  void _showMessageActionsModal(BuildContext context, Message message) {
    final channel = StreamChannel.of(context).channel;
    final currentUser = StreamChat.of(context).currentUser;
    final isMyMessage = message.user?.id == currentUser?.id;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Reply action
                ListTile(
                  leading: Icon(Icons.reply, color: AppColors.primaryColor),
                  title: Text(
                    AppLocalizations.of(context).chatReply,
                    style: AppTextStyleSU.medium16(AppColors.primaryText),
                  ),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    _setQuotedMessage(message);
                  },
                ),
                // Copy action (only for text messages)
                if (message.text?.isNotEmpty == true)
                  ListTile(
                    leading: Icon(Icons.copy, color: AppColors.primaryColor),
                    title: Text(
                      AppLocalizations.of(context).chatCopy,
                      style: AppTextStyleSU.medium16(AppColors.primaryText),
                    ),
                    onTap: () {
                      Navigator.pop(bottomSheetContext);
                      // Copy message text to clipboard
                      if (message.text != null) {
                        Clipboard.setData(ClipboardData(text: message.text!));
                        Fluttertoast.showToast(
                          msg: AppLocalizations.of(context).chatMessageCopied,
                        );
                      }
                    },
                  ),
                // Edit action (only for own messages)
                if (isMyMessage && message.text?.isNotEmpty == true)
                  ListTile(
                    leading: Icon(Icons.edit, color: AppColors.primaryColor),
                    title: Text(
                      AppLocalizations.of(context).chatEdit,
                      style: AppTextStyleSU.medium16(AppColors.primaryText),
                    ),
                    onTap: () {
                      Navigator.pop(bottomSheetContext);
                      _startEditing(message);
                    },
                  ),
                // Delete action (only for own messages)
                if (isMyMessage)
                  ListTile(
                    leading: Icon(Icons.delete, color: AppColors.errorColor),
                    title: Text(
                      AppLocalizations.of(context).chatDelete,
                      style: AppTextStyleSU.medium16(AppColors.errorColor),
                    ),
                    onTap: () async {
                      Navigator.pop(bottomSheetContext);
                      // Show confirmation dialog
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder:
                            (ctx) => AlertDialog(
                              title: Text(
                                AppLocalizations.of(context).chatDeleteMessage,
                              ),
                              content: Text(
                                AppLocalizations.of(
                                  context,
                                ).chatDeleteMessageConfirm,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: Text(
                                    AppLocalizations.of(context).cancel,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: Text(
                                    AppLocalizations.of(context).chatDelete,
                                    style: TextStyle(
                                      color: AppColors.errorColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                      );
                      if (confirm == true) {
                        await channel.deleteMessage(message);
                      }
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Attachment tap handlers
  void _handleEventsTap(BuildContext context, Attachment attachment) {
    final eventId = attachment.extraData['event_id'] as String?;
    final eventTitle =
        attachment.extraData['event_title'] as String? ?? 'Event';
    debugPrint('Event tapped: $eventTitle (ID: $eventId)');
    // TODO: Navigate to event details or open event
  }

  void _handleMeetingTap(BuildContext context, Attachment attachment) {
    final meetingId = attachment.extraData['meeting_id'] as String?;
    final meetingLink = attachment.extraData['meeting_link'] as String?;
    debugPrint('Meeting tapped: ID: $meetingId, Link: $meetingLink');
    // TODO: Open meeting link or navigate to meeting details
  }

  void _handlePaymentTap(BuildContext context, Attachment attachment) {
    final paymentId = attachment.extraData['payment_id'] as String?;
    final paymentLink = attachment.extraData['payment_link'] as String?;
    debugPrint('Payment tapped: ID: $paymentId, Link: $paymentLink');
    // TODO: Open payment details or process payment
  }

  void _handleLocationTap(BuildContext context, Attachment attachment) {
    final latitude = attachment.extraData['latitude'];
    final longitude = attachment.extraData['longitude'];
    debugPrint('Location tapped: $latitude, $longitude');
  }

  void _handleDocumentTap(BuildContext context, Attachment attachment) {
    final documentUrl = attachment.extraData['document_url'] as String?;
    final documentName = attachment.extraData['document_name'] as String?;
    debugPrint('Document tapped: $documentName, URL: $documentUrl');
    // TODO: Download or preview document
  }

  Widget _buildEmptyState(
    BuildContext context,
    Channel channel,
    String displayName,
    String? avatarUrl,
  ) {
    final initials = getInitials(displayName);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 60.r,
              backgroundColor: AppColors.secondaryText,
              backgroundImage:
                  avatarUrl != null
                      ? CachedNetworkImageProvider(avatarUrl)
                      : null,
              child:
                  avatarUrl == null
                      ? Text(
                        initials,
                        style: TextStyle(
                          fontSize: 32.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      )
                      : null,
            ),
            SizedBox(height: 16.h),
            Text(
              displayName,
              style: AppTextStyleSU.semiBold18(AppColors.blackColor),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              AppLocalizations.of(context).chatSendMessagePrompt,
              style: AppTextStyleSU.regular14(AppColors.primaryButtonColor),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            OutlinedButton(
              onPressed: () {
                channel.sendMessage(Message(text: 'Hey there 👋'));
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.primaryColor, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
              ),
              child: Text(
                AppLocalizations.of(context).chatWaveHello,
                style: AppTextStyleSU.semiBold14(AppColors.primaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildSelectionAppBar(BuildContext context) {
    final channel = StreamChannel.of(context).channel;
    final totalMessages =
        channel.state?.messages.where((m) => !m.isDeleted).length ?? 0;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        onPressed: _exitSelectionMode,
        icon: Icon(
          Icons.arrow_back_ios,
          color: AppColors.primaryColor,
          size: 20.sp,
        ),
      ),
      title: Text(
        '${_selectedMessageIds.length} / $totalMessages',
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryText,
        ),
      ),
      actions: [
        PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            color: AppColors.primaryColor,
            size: 24.sp,
          ),
          color: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 8,
          shadowColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),

          constraints: BoxConstraints(minWidth: 180.sp),
          offset: Offset(0, 48.h),
          onSelected: (value) => _handleSelectionAction(value, channel),
          itemBuilder:
              (context) => [
                _buildPopupItem(
                  icon: Icons.delete_outline,
                  label: AppLocalizations.of(context).chatDelete,
                  value: 'delete',
                  color: AppColors.errorColor,
                ),
                _buildPopupItem(
                  icon: Icons.flag_outlined,
                  label: AppLocalizations.of(context).chatReport,
                  value: 'report',
                  color: AppColors.errorColor,
                ),
              ],
        ),
      ],
    );
  }

  void _handleSelectionAction(String action, Channel channel) async {
    switch (action) {
      case 'copy':
        final texts =
            _selectedMessages
                .where((m) => m.text?.isNotEmpty == true)
                .map((m) => m.text!)
                .toList();
        if (texts.isNotEmpty) {
          Clipboard.setData(ClipboardData(text: texts.join('\n')));
          Fluttertoast.showToast(
            msg: AppLocalizations.of(context).chatCopiedToClipboard,
          );
        }
        _exitSelectionMode();
      case 'delete':
        final currentUserId = StreamChat.of(context).currentUser?.id;
        final ownMessages =
            _selectedMessages
                .where((m) => m.user?.id == currentUserId)
                .toList();
        if (ownMessages.isEmpty) {
          Fluttertoast.showToast(
            msg: AppLocalizations.of(context).chatCanOnlyDeleteOwnMessages,
          );
          return;
        }
        final confirm = await showDialog<bool>(
          context: context,
          builder:
              (ctx) => AlertDialog(
                title: Text(AppLocalizations.of(context).chatDeleteMessages),
                content: Text(
                  'Delete ${ownMessages.length} message${ownMessages.length > 1 ? 's' : ''}?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(AppLocalizations.of(context).cancel),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(
                      AppLocalizations.of(context).chatDelete,
                      style: TextStyle(color: AppColors.errorColor),
                    ),
                  ),
                ],
              ),
        );
        if (confirm == true) {
          for (final msg in ownMessages) {
            await channel.deleteMessage(msg);
          }
          _exitSelectionMode();
        }
      case 'star':
        final messagesToPin = _selectedMessages.toList();
        _exitSelectionMode();
        try {
          for (final msg in messagesToPin) {
            if (msg.pinned) {
              await channel.unpinMessage(msg);
            } else {
              await channel.pinMessage(msg);
            }
          }
          if (mounted) {
            final allPinned = messagesToPin.every((m) => m.pinned);
            Fluttertoast.showToast(
              msg:
                  allPinned
                      ? AppLocalizations.of(context).chatMessagesUnstarred
                      : AppLocalizations.of(context).chatMessagesStarred,
            );
          }
        } catch (e) {
          if (mounted) {
            Fluttertoast.showToast(
              msg: AppLocalizations.of(context).chatFailedToUpdateStarred,
            );
          }
        }
      case 'report':
        final messagesToReport = _selectedMessages.toList();
        _exitSelectionMode();
        if (messagesToReport.isNotEmpty) {
          _reportMessages(messagesToReport);
        }
    }
  }

  Widget _buildSelectionBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomAction(
                svg: ImagePath.copy,
                label: AppLocalizations.of(context).chatCopy,
                onTap:
                    () => _handleSelectionAction(
                      'copy',
                      StreamChannel.of(context).channel,
                    ),
              ),
              if (_selectedMessages.length == 1 &&
                  _selectedMessages.first.user?.id ==
                      StreamChat.of(context).currentUser?.id &&
                  _selectedMessages.first.text?.isNotEmpty == true)
                _buildBottomAction(
                  svg: ImagePath.edit03,
                  label: AppLocalizations.of(context).chatEdit,
                  onTap: () {
                    final msg = _selectedMessages.first;
                    _exitSelectionMode();
                    _startEditing(msg);
                  },
                ),
              Builder(
                builder: (context) {
                  final allPinned =
                      _selectedMessages.isNotEmpty &&
                      _selectedMessages.every((m) => m.pinned);
                  return _buildBottomAction(
                    svg:
                        allPinned
                            ? ImagePath.starFilledIcon
                            : ImagePath.starOutLineIcon,
                    label:
                        allPinned
                            ? AppLocalizations.of(context).chatUnstar
                            : AppLocalizations.of(context).chatStar,
                    onTap:
                        () => _handleSelectionAction(
                          'star',
                          StreamChannel.of(context).channel,
                        ),
                  );
                },
              ),
              _buildBottomAction(
                svg: ImagePath.cornerUpLeft,
                label: AppLocalizations.of(context).chatReply,
                onTap: () {
                  if (_selectedMessages.isNotEmpty) {
                    _setQuotedMessage(_selectedMessages.last);
                  }
                  _exitSelectionMode();
                },
              ),
              _buildBottomAction(
                svg: ImagePath.cornerUpRight,
                label: AppLocalizations.of(context).chatForward,
                onTap: () {
                  Fluttertoast.showToast(
                    msg: AppLocalizations.of(context).chatComingSoon,
                  );
                  _exitSelectionMode();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomAction({
    required String svg,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final c = color ?? AppColors.subTextColor;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgIcon(assetPath: svg, color: Colors.black),
          SizedBox(height: 4.h),
          Text(label, style: AppTextStyleSU.regular12(c)),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildEditAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        onPressed: _clearEditing,
        icon: Icon(
          Icons.arrow_back_ios,
          color: AppColors.primaryColor,
          size: 20.sp,
        ),
      ),
      centerTitle: true,
      title: Text(
        AppLocalizations.of(context).chatEditMessage,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryText,
        ),
      ),
      actions: [
        PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            color: AppColors.primaryColor,
            size: 24.sp,
          ),
          color: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 8,
          shadowColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          offset: Offset(0, 48.h),
          onSelected: (value) {},
          itemBuilder: (context) => [],
        ),
      ],
    );
  }

  PreferredSizeWidget _buildSearchAppBar() {
    var borderStyle = OutlineInputBorder(
      borderSide: BorderSide(color: AppColors.selectedBGColor),
      borderRadius: BorderRadius.circular(32.r),
    );

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        onPressed: _stopSearch,
        icon: Icon(
          Icons.arrow_back_ios,
          color: AppColors.primaryColor,
          size: 20.sp,
        ),
      ),
      actions: [SizedBox(width: 10.r)],
      titleSpacing: 0,
      title: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: (value) => setState(() => _searchQuery = value.trim()),
        style: AppTextStyleSU.regular14(AppColors.primaryText),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).chatSearchTerm,
          hintStyle: AppTextStyleSU.regular14(AppColors.secondaryText),
          prefixIcon: Icon(
            Icons.search,
            color: AppColors.secondaryText,
            size: 20.sp,
          ),
          filled: true,
          fillColor: AppColors.selectedBGColor,
          border: borderStyle,
          enabledBorder: borderStyle,
          focusedBorder: borderStyle,
          contentPadding: EdgeInsets.symmetric(vertical: 12.h),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final channel = StreamChannel.of(context).channel;
    final currentUser = StreamChat.of(context).currentUser;

    // Get other members
    final otherMembers =
        channel.state?.members
            .where((m) => m.userId != currentUser?.id)
            .toList() ??
        [];

    final displayName = _getDisplayName(channel, otherMembers);
    final avatarUrl = _getAvatarUrl(channel, otherMembers);
    final isOnline = _isUserOnline(otherMembers);

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: Icon(
          Icons.arrow_back_ios,
          color: AppColors.primaryColor,
          size: 20.sp,
        ),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          _buildAvatar(avatarUrl, isOnline, displayName),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isOnline)
                  Text(
                    AppLocalizations.of(context).chatOnline,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.verifyColor,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () {
            _startVoiceCall(context, displayName, avatarUrl);
          },
          icon: Icon(
            Icons.phone_outlined,
            color: AppColors.primaryColor,
            size: 24.sp,
          ),
        ),
        PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            color: AppColors.primaryColor,
            size: 24.sp,
          ),
          color: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 8,
          shadowColor: Color(0x5050501A).withAlpha(40),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          offset: Offset(0, 48.h),
          onSelected: (value) {
            switch (value) {
              case 'search':
                _startSearch();
              case 'mute':
                _muteDialog();
              case 'delete':
                _deleteChatDialog();
              case 'block':
                if (_isBlocked) {
                  if (otherMembers.isNotEmpty) {
                    _unblockUser(otherMembers.first.userId!, displayName);
                  }
                } else {
                  if (otherMembers.isNotEmpty) {
                    _blockUserDialog(displayName, otherMembers.first.userId!);
                  }
                }
              case 'report':
                if (otherMembers.isNotEmpty) {
                  _reportUser(displayName, otherMembers.first.userId!);
                }
              default:
                break;
            }
          },
          itemBuilder:
              (context) => [
                _buildPopupItem(
                  svgPath: ImagePath.copy,
                  label: AppLocalizations.of(context).search,
                  value: 'search',
                ),
                _buildPopupItem(
                  icon: Icons.description_outlined,
                  label: AppLocalizations.of(context).chatDocumentsAndMedia,
                  value: 'documents',
                ),
                _buildPopupItem(
                  icon:
                      channel.isMuted
                          ? Icons.notifications_outlined
                          : Icons.notifications_off_outlined,
                  label:
                      channel.isMuted
                          ? AppLocalizations.of(context).chatUnmute
                          : AppLocalizations.of(context).chatMute,
                  value: 'mute',
                ),
                _buildPopupItem(
                  icon: Icons.delete_outline,
                  label: AppLocalizations.of(context).chatDeleteChat,
                  value: 'delete',
                ),
                PopupMenuDivider(
                  thickness: 5,
                  color: AppColors.backButtonBGColor,
                ),
                _buildPopupItem(
                  icon: _isBlocked ? Icons.check_circle_outline : Icons.block,
                  label:
                      _isBlocked
                          ? AppLocalizations.of(context).chatUnblock
                          : AppLocalizations.of(context).chatBlock,
                  value: 'block',
                  color: _isBlocked ? null : AppColors.errorColor,
                ),
                _buildPopupItem(
                  icon: Icons.flag_outlined,
                  label: AppLocalizations.of(context).chatReport,
                  value: 'report',
                  color: AppColors.errorColor,
                ),
              ],
        ),
      ],
    );
  }

  Widget _buildBlockedBar(String displayName, List<Member> otherMembers) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.lightGrayBorderColor, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Text(
                'You blocked $displayName',
                style: AppTextStyleSU.regular14(AppColors.secondaryText),
              ),
            ),
            SizedBox(width: 12.w),
            ElevatedButton(
              onPressed: () {
                if (otherMembers.isNotEmpty) {
                  _unblockUser(otherMembers.first.userId!, displayName);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                elevation: 0,
              ),
              child: Text(
                AppLocalizations.of(context).chatUnblock,
                style: AppTextStyleSU.medium14(Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildPopupItem({
    IconData? icon,
    String? svgPath,
    required String label,
    required String value,
    Color? color,
  }) {
    final itemColor = color ?? AppColors.primaryText;
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          if (svgPath != null)
            SvgIcon(
              assetPath: svgPath,
              height: 20.sp,
              width: 20.sp,
              // color: itemColor,
            )
          else if (icon != null)
            Icon(icon, size: 20.sp, color: itemColor)
          else
            SizedBox(width: 0.sp),
          if (icon != null || svgPath != null) SizedBox(width: 12.w),
          Text(label, style: AppTextStyleSU.medium14(itemColor)),
        ],
      ),
    );
  }

  Widget _buildAvatar(String? avatarUrl, bool isOnline, String displayName) {
    final initials = getInitials(displayName);

    return Stack(
      children: [
        CircleAvatar(
          radius: 20.r,
          backgroundColor: AppColors.searchFieldBGColor,
          backgroundImage:
              avatarUrl != null ? CachedNetworkImageProvider(avatarUrl) : null,
          child:
              avatarUrl == null
                  ? Text(
                    initials,
                    style: AppTextStyleSU.semiBold12(AppColors.primaryColor),
                  )
                  : null,
        ),
        if (isOnline)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 12.w,
              height: 12.h,
              decoration: BoxDecoration(
                color: AppColors.verifyColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  String? _getAvatarUrl(Channel channel, List<Member> otherMembers) {
    final channelImage = channel.extraData['image'] as String?;
    if (channelImage != null && channelImage.isNotEmpty) {
      return channelImage;
    }

    if (otherMembers.isNotEmpty) {
      return otherMembers.first.user?.image;
    }

    return null;
  }

  String _trimRepeatedTrailingInitial(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 &&
        parts.last.length == 1 &&
        parts[parts.length - 2].toLowerCase() == parts.last.toLowerCase()) {
      parts.removeLast();
    }
    return parts.join(' ');
  }

  String _getDisplayName(Channel channel, List<Member> otherMembers) {
    final channelName = channel.extraData['name'] as String?;
    if (channelName != null && channelName.isNotEmpty) {
      return channelName;
    }

    if (otherMembers.length == 1) {
      final user = otherMembers.first.user;
      return _trimRepeatedTrailingInitial(user?.name ?? user?.id ?? 'Unknown');
    }

    if (otherMembers.isNotEmpty) {
      final names =
          otherMembers
              .take(2)
              .map(
                (m) => _trimRepeatedTrailingInitial(
                  m.user?.name ?? m.user?.id ?? 'Unknown',
                ),
              )
              .toList();

      if (otherMembers.length > 2) {
        return '${names.join(', ')}, & +${otherMembers.length - 2}';
      }
      return names.join(', ');
    }

    return 'Unknown Chat';
  }

  bool _isUserOnline(List<Member> otherMembers) {
    if (otherMembers.length == 1) {
      return otherMembers.first.user?.online ?? false;
    }
    return false;
  }

  Widget _buildActiveCallBanner(
    BuildContext context,
    IncomingCallState callState,
  ) {
    return GestureDetector(
      onTap: () => _navigateToActiveCall(context, callState),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(color: AppColors.lightGrayBorderColor, width: 1),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).chatCallInProgress,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    AppLocalizations.of(context).chatYouAnswered,
                    style: AppTextStyleSU.regular14(AppColors.secondaryText),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColors.backButtonBGColor,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8.r,
                    height: 8.r,
                    decoration: const BoxDecoration(
                      color: AppColors.errorColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    callState.activeCallFormattedDuration,
                    style: AppTextStyleSU.medium14(AppColors.primaryText),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToActiveCall(
    BuildContext context,
    IncomingCallState callState,
  ) {
    final participant = callState.activeCallParticipant;
    final call = callState.activeCall;
    final callId = callState.activeCallId;
    if (participant == null || call == null || callId == null) return;

    final channel = StreamChannel.of(context).channel;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => VideoCallScreen(
              participant: participant,
              isOutgoing: false,
              videoClient: stream_video.StreamVideo.instance,
              callId: callId,
              existingCall: call,
              isGroupCall: callState.isActiveCallGroup,
              groupName: callState.activeCallGroupName,
              autoAccept: true,
              initialDurationSeconds: callState.activeCallDurationSeconds,
              chatChannel: channel,
              onDeclineWithMessage: (message) {
                channel.sendMessage(Message(text: message));
              },
            ),
      ),
    );
  }

  Widget _buildIncomingCallBanner(BuildContext context) {
    final incomingCallCubit = context.read<IncomingCallCubit>();
    final channel = StreamChannel.of(context).channel;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.lightGrayBorderColor, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).chatIncomingVoiceCall,
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
                SizedBox(height: 2.h),
                Text(
                  AppLocalizations.of(context).chatNotAnsweredYet,
                  style: AppTextStyleSU.regular14(AppColors.secondaryText),
                ),
              ],
            ),
          ),
          // Reject button
          GestureDetector(
            onTap: () => incomingCallCubit.rejectCall(),
            child: Container(
              width: 48.r,
              height: 48.r,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.errorColor,
              ),
              child: Padding(
                padding: EdgeInsets.all(14.0.sp),
                child: Transform.rotate(
                  angle: 2.35,
                  child: SvgIcon(
                    assetPath: ImagePath.callIcon,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          // Accept button
          GestureDetector(
            onTap:
                () => incomingCallCubit.acceptCall(
                  onDeclineWithMessage: (message) {
                    channel.sendMessage(Message(text: message));
                  },
                ),
            child: Container(
              width: 48.r,
              height: 48.r,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.verifyColor,
              ),
              child: Padding(
                padding: EdgeInsets.all(14.0.sp),
                child: SvgIcon(
                  assetPath: ImagePath.callIcon,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startVoiceCall(
    BuildContext context,
    String displayName,
    String? avatarUrl,
  ) {
    final channel = StreamChannel.of(context).channel;
    final currentUser = StreamChat.of(context).currentUser;

    // Get video client from StreamVideo singleton instance
    final stream_video.StreamVideo videoClient;
    try {
      videoClient = stream_video.StreamVideo.instance;
    } catch (e) {
      Fluttertoast.showToast(
        msg: AppLocalizations.of(context).chatCallServiceNotAvailable,
        toastLength: Toast.LENGTH_SHORT,
      );
      return;
    }

    final otherMembers =
        channel.state?.members
            .where((m) => m.userId != currentUser?.id)
            .toList() ??
        [];

    final isGroup = otherMembers.length > 1;

    // For 1-on-1: use the single other user. For group: use first member as primary.
    final primaryParticipant =
        otherMembers.isNotEmpty
            ? AudioCallParticipant(
              id: otherMembers.first.userId ?? '',
              name:
                  otherMembers.first.user?.name ??
                  otherMembers.first.userId ??
                  'Unknown',
              avatarUrl: otherMembers.first.user?.image,
            )
            : const AudioCallParticipant(id: '', name: 'Unknown');

    // Build group participants list
    final groupParticipants =
        otherMembers.map((m) {
          return AudioCallParticipant(
            id: m.userId ?? '',
            name: m.user?.name ?? m.userId ?? 'Unknown',
            avatarUrl: m.user?.image,
          );
        }).toList();

    // Generate a unique call ID using channel ID
    // Sanitize channel ID: Stream Video only allows a-z, 0-9, _, -
    final uniqueIdentifier = Uuid().v4();
    final callId =
        'call_${uniqueIdentifier}_${DateTime.now().millisecondsSinceEpoch}';

    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (ctx) => VideoCallScreen(
              participant: primaryParticipant,
              isOutgoing: true,
              videoClient: videoClient,
              callId: callId,
              isGroupCall: isGroup,
              groupName: isGroup ? displayName : null,
              groupParticipants: isGroup ? groupParticipants : const [],
              chatChannel: channel,
              onDeclineWithMessage: (message) {
                channel.sendMessage(Message(text: message));
              },
            ),
      ),
    );
  }
}
