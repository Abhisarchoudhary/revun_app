import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/invite_to_tour/widgets/invite_card_widget.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class InviteChatView extends StatefulWidget {
  final String userName;
  final String? userImagePath;

  const InviteChatView({
    super.key,
    required this.userName,
    this.userImagePath,
  });

  @override
  State<InviteChatView> createState() => _InviteChatViewState();
}

class _InviteChatViewState extends State<InviteChatView> {
  final _messageController = TextEditingController();
  final _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _messageController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _messageController.removeListener(_onTextChanged);
    _messageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = _messageController.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.bottomRight,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 4.h,
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _buildInviteCard(),
                ),
              ),
            ),
          ),
          _buildChatInput(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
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
          CircleAvatar(
            radius: 20.r,
            backgroundImage: AssetImage(
              widget.userImagePath ?? ImagePath.person3,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              widget.userName,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () {
            // TODO: Call action
          },
          icon: Icon(
            Icons.phone_outlined,
            color: AppColors.primaryColor,
            size: 24.sp,
          ),
        ),
        IconButton(
          onPressed: () {
            // TODO: More options
          },
          icon: Icon(
            Icons.more_vert,
            color: AppColors.primaryColor,
            size: 24.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildInviteCard() {
    return InviteCardWidget(
      eventTitle: AppLocalizations.of(context).inviteToTourConsultationFinancing,
      tourType: AppLocalizations.of(context).inviteToTourInPersonTour,
      address: '422 Cherry Street, Toronto, ON',
      date: 'Thursday, May 14, 2025',
      time: '10:30 AM (Local Time)',
      onCancelInvite: () {
        // TODO: Cancel invite action
      },
    );
  }

  Widget _buildChatInput() {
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
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildAttachmentButton(),
              SizedBox(width: 12.w),
              Expanded(child: _buildTextField()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttachmentButton() {
    return Container(
      width: 48.r,
      height: 48.r,
      decoration: BoxDecoration(
        color: AppColors.searchFieldBGColor,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.add, size: 24.r, color: AppColors.primaryColor),
    );
  }

  Widget _buildTextField() {
    return Container(
      constraints: BoxConstraints(maxHeight: 120.h),
      decoration: BoxDecoration(
        color: AppColors.searchFieldBGColor,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: TextField(
        controller: _messageController,
        focusNode: _focusNode,
        maxLines: null,
        textCapitalization: TextCapitalization.sentences,
        style: AppTextStyleSU.regular16(AppColors.primaryText),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).inviteToTourStartTyping,
          hintStyle: AppTextStyleSU.regular13(AppColors.secondaryText),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(color: AppColors.selectedBGColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(color: AppColors.selectedBGColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(color: AppColors.selectedBGColor),
          ),
          fillColor: AppColors.selectedBGColor,
          filled: true,
          suffixIcon: !_hasText
              ? Icon(
                  Icons.mic,
                  size: 24.r,
                  color: AppColors.primaryColor,
                )
              : null,
        ),
      ),
    );
  }
}
