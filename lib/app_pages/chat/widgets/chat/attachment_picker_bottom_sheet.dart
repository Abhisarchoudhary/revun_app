import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

/// Enum representing different chat attachment picker options
enum ChatAttachmentType { events, meeting, payment, location, media, documents }

/// Model for attachment option configuration
class AttachmentOption {
  final ChatAttachmentType type;
  final String label;
  final String icon;
  final VoidCallback? onTap;

  const AttachmentOption({
    required this.type,
    required this.label,
    required this.icon,
    this.onTap,
  });
}

/// A modular bottom sheet for picking attachments
class AttachmentPickerBottomSheet extends StatelessWidget {
  /// Callback when an attachment type is selected
  final void Function(ChatAttachmentType type)? onAttachmentSelected;

  /// Custom attachment options (optional - uses defaults if not provided)
  final List<AttachmentOption>? customOptions;

  /// Whether to show the drag handle
  final bool showDragHandle;

  const AttachmentPickerBottomSheet({
    super.key,
    this.onAttachmentSelected,
    this.customOptions,
    this.showDragHandle = true,
  });

  /// Shows the attachment picker as a modal bottom sheet
  static Future<ChatAttachmentType?> show(
    BuildContext context, {
    void Function(ChatAttachmentType type)? onAttachmentSelected,
    List<AttachmentOption>? customOptions,
    bool showDragHandle = true,
  }) {
    return showModalBottomSheet<ChatAttachmentType>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => AttachmentPickerBottomSheet(
            onAttachmentSelected: onAttachmentSelected,
            customOptions: customOptions,
            showDragHandle: showDragHandle,
          ),
    );
  }

  /// Default attachment options
  List<AttachmentOption> _defaultOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      AttachmentOption(
        type: ChatAttachmentType.events,
        label: l10n.chatAttachmentEvents,
        icon: ImagePath.events,
      ),
      AttachmentOption(
        type: ChatAttachmentType.meeting,
        label: l10n.chatAttachmentMeeting,
        icon: ImagePath.meeting,
      ),
      AttachmentOption(
        type: ChatAttachmentType.payment,
        label: l10n.chatAttachmentPayment,
        icon: ImagePath.payment,
      ),
      AttachmentOption(
        type: ChatAttachmentType.location,
        label: l10n.chatAttachmentLocation,
        icon: ImagePath.location,
      ),
      AttachmentOption(
        type: ChatAttachmentType.media,
        label: l10n.chatAttachmentMedia,
        icon: ImagePath.media,
      ),
      AttachmentOption(
        type: ChatAttachmentType.documents,
        label: l10n.chatAttachmentDocuments,
        icon: ImagePath.document,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final options = customOptions ?? _defaultOptions(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDragHandle) _buildDragHandle(),
          Padding(
            padding: EdgeInsets.fromLTRB(
              24.w,
              16.h,
              24.w,
              24.h + bottomPadding,
            ),
            child: _buildOptionsGrid(context, options),
          ),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: Container(
        width: 40.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: AppColors.lightGrayBorderColor,
          borderRadius: BorderRadius.circular(2.r),
        ),
      ),
    );
  }

  Widget _buildOptionsGrid(
    BuildContext context,
    List<AttachmentOption> options,
  ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 0.9,
      ),
      itemCount: options.length,
      itemBuilder: (context, index) {
        final option = options[index];
        return _AttachmentOptionItem(
          option: option,
          onTap: () => _handleOptionTap(context, option),
        );
      },
    );
  }

  void _handleOptionTap(BuildContext context, AttachmentOption option) {
    // Call custom onTap if provided
    option.onTap?.call();

    // Call the general callback
    onAttachmentSelected?.call(option.type);

    // Close the bottom sheet and return the selected type
    Navigator.of(context).pop<ChatAttachmentType>(option.type);
  }
}

/// Individual attachment option item widget
class _AttachmentOptionItem extends StatelessWidget {
  final AttachmentOption option;
  final VoidCallback onTap;

  const _AttachmentOptionItem({required this.option, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72.r,
            height: 72.r,
            decoration: BoxDecoration(
              color: AppColors.selectedBGColor,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Center(
              child: SvgIcon(
                assetPath: option.icon,
                height: 32.r,
                width: 32.r,
                color: AppColors.primaryColor,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            option.label,
            style: AppTextStyleSU.medium14(AppColors.primaryText),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Extension to easily get icon for attachment type
extension ChatAttachmentTypeExtension on ChatAttachmentType {
  IconData get icon {
    switch (this) {
      case ChatAttachmentType.events:
        return Icons.calendar_today_outlined;
      case ChatAttachmentType.meeting:
        return Icons.calendar_month_outlined;
      case ChatAttachmentType.payment:
        return Icons.monitor_outlined;
      case ChatAttachmentType.location:
        return Icons.location_on_outlined;
      case ChatAttachmentType.media:
        return Icons.image_outlined;
      case ChatAttachmentType.documents:
        return Icons.description_outlined;
    }
  }

  String get label {
    switch (this) {
      case ChatAttachmentType.events:
        return 'Events';
      case ChatAttachmentType.meeting:
        return 'Meeting';
      case ChatAttachmentType.payment:
        return 'Payment';
      case ChatAttachmentType.location:
        return 'Location';
      case ChatAttachmentType.media:
        return 'Media';
      case ChatAttachmentType.documents:
        return 'Documents';
    }
  }
}
