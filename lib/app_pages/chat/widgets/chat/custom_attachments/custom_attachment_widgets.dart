import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

/// Widget to display an events attachment
class EventsAttachmentWidget extends StatelessWidget {
  final Attachment attachment;
  final VoidCallback? onTap;

  const EventsAttachmentWidget({
    super.key,
    required this.attachment,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final extraData = attachment.extraData;
    final eventTitle =
        extraData['event_title'] as String? ??
        AppLocalizations.of(context).chatAttachmentEvent;
    final eventDate = extraData['event_date'] as String? ?? '';
    final eventTime = extraData['event_time'] as String?;
    final eventLocation = extraData['event_location'] as String?;
    final imageUrl = extraData['image_url'] as String?;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(maxWidth: 250.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.lightGrayBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Event image or placeholder
            if (imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  height: 120.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder:
                      (context, url) => Container(
                        height: 120.h,
                        color: AppColors.searchFieldBGColor,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryColor,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                  errorWidget:
                      (context, url, error) => Container(
                        height: 120.h,
                        color: AppColors.searchFieldBGColor,
                        child: Icon(
                          Icons.event,
                          size: 40.sp,
                          color: AppColors.secondaryText,
                        ),
                      ),
                ),
              )
            else
              Container(
                height: 80.h,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(12.r),
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.event,
                    size: 40.sp,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),

            // Event details
            Padding(
              padding: EdgeInsets.all(12.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eventTitle,
                    style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 14.sp,
                        color: AppColors.secondaryText,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        eventTime != null
                            ? '$eventDate at $eventTime'
                            : eventDate,
                        style: AppTextStyleSU.regular12(
                          AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                  if (eventLocation != null) ...[
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14.sp,
                          color: AppColors.secondaryText,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            eventLocation,
                            style: AppTextStyleSU.regular12(
                              AppColors.secondaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget to display a meeting attachment
class MeetingAttachmentWidget extends StatelessWidget {
  final Attachment attachment;
  final VoidCallback? onTap;

  const MeetingAttachmentWidget({
    super.key,
    required this.attachment,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final extraData = attachment.extraData;
    final meetingTitle =
        extraData['meeting_title'] as String? ??
        AppLocalizations.of(context).chatAttachmentMeeting;
    final meetingDate = extraData['meeting_date'] as String? ?? '';
    final meetingTime = extraData['meeting_time'] as String? ?? '';
    final durationMinutes = extraData['duration_minutes'] as int?;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(maxWidth: 250.w),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: AppColors.primaryColor.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48.r,
              height: 48.r,
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(Icons.videocam, color: Colors.white, size: 24.sp),
            ),
            SizedBox(width: 12.w),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    meetingTitle,
                    style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '$meetingDate at $meetingTime',
                    style: AppTextStyleSU.regular12(AppColors.secondaryText),
                  ),
                  if (durationMinutes != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      '$durationMinutes min',
                      style: AppTextStyleSU.regular12(AppColors.secondaryText),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget to display a payment attachment
class PaymentAttachmentWidget extends StatelessWidget {
  final Attachment attachment;
  final VoidCallback? onTap;

  const PaymentAttachmentWidget({
    super.key,
    required this.attachment,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final extraData = attachment.extraData;
    final amount = extraData['amount'] as num? ?? 0;
    final currency = extraData['currency'] as String? ?? 'USD';
    final description = extraData['description'] as String?;
    final status = extraData['status'] as String? ?? 'pending';

    final statusColor = switch (status.toLowerCase()) {
      'completed' || 'paid' => AppColors.verifyColor,
      'pending' => AppColors.warningColor,
      'failed' || 'cancelled' => AppColors.errorColor,
      _ => AppColors.secondaryText,
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(maxWidth: 250.w),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.lightGrayBorderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48.r,
              height: 48.r,
              decoration: BoxDecoration(
                color: AppColors.verifyColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                Icons.payment,
                color: AppColors.verifyColor,
                size: 24.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$currency ${amount.toStringAsFixed(2)}',
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  if (description != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      description,
                      style: AppTextStyleSU.regular12(AppColors.secondaryText),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget to display a location attachment using Stream Chat's WrapAttachmentWidget
class LocationAttachmentWidget extends StatelessWidget {
  final Attachment attachment;
  final VoidCallback? onTap;

  const LocationAttachmentWidget({
    super.key,
    required this.attachment,
    this.onTap,
  });

  /// Builds the static map URL from coordinates using Google Static Maps API
  String _buildMapAttachment(String lat, String long) {
    final url = Uri(
      scheme: 'https',
      host: 'maps.googleapis.com',
      path: '/maps/api/staticmap',
      queryParameters: {
        'center': '$lat,$long',
        'zoom': '15',
        'size': '600x300',
        'maptype': 'roadmap',
        'markers': 'color:red|$lat,$long',
        'key': googleApiKey,
      },
    );
    return url.toString();
  }

  @override
  Widget build(BuildContext context) {
    final extraData = attachment.extraData;

    // Get latitude and longitude (stored as strings per Stream docs)
    final lat = extraData['latitude']?.toString() ?? '0';
    final long = extraData['longitude']?.toString() ?? '0';
    final placeName = extraData['place_name'] as String?;

    // Build the map image widget
    final attachmentWidget = GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Map thumbnail image
          Image.network(
            _buildMapAttachment(lat, long),
            height: 150.h,
            width: double.infinity,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                height: 150.h,
                color: AppColors.searchFieldBGColor,
                child: Center(
                  child: CircularProgressIndicator(
                    value:
                        loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                    strokeWidth: 2,
                    color: AppColors.primaryColor,
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 150.h,
                color: AppColors.searchFieldBGColor,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.map_outlined,
                        size: 40.sp,
                        color: AppColors.secondaryText,
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        AppLocalizations.of(context).chatAttachmentMapUnavailable,
                        style: AppTextStyleSU.regular12(
                          AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          // Location info bar
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            color: Colors.white,
            child: Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: AppColors.errorColor,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    placeName ?? 'Location: $lat, $long',
                    style: AppTextStyleSU.medium14(AppColors.primaryText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: AppColors.secondaryText,
                  size: 20.sp,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    // Use WrapAttachmentWidget as recommended by Stream docs
    return WrapAttachmentWidget(
      attachmentWidget: attachmentWidget,
      attachmentShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
    );
  }
}

/// Widget to display a document attachment
class DocumentAttachmentWidget extends StatelessWidget {
  final Attachment attachment;
  final VoidCallback? onTap;

  const DocumentAttachmentWidget({
    super.key,
    required this.attachment,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final extraData = attachment.extraData;
    final documentName =
        extraData['document_name'] as String? ??
        AppLocalizations.of(context).chatAttachmentDocument;
    final documentType = extraData['document_type'] as String? ?? 'file';
    final fileSizeBytes = extraData['file_size_bytes'] as int?;

    final iconData = _getDocumentIcon(documentType);
    final iconColor = _getDocumentColor(documentType);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(maxWidth: 250.w),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.lightGrayBorderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48.r,
              height: 48.r,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(iconData, color: iconColor, size: 24.sp),
            ),
            SizedBox(width: 12.w),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    documentName,
                    style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    fileSizeBytes != null
                        ? '${documentType.toUpperCase()} • ${_formatFileSize(fileSizeBytes)}'
                        : documentType.toUpperCase(),
                    style: AppTextStyleSU.regular12(AppColors.secondaryText),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Icon(Icons.download, color: AppColors.primaryColor, size: 20.sp),
          ],
        ),
      ),
    );
  }

  IconData _getDocumentIcon(String type) {
    return switch (type.toLowerCase()) {
      'pdf' => Icons.picture_as_pdf,
      'doc' || 'docx' => Icons.description,
      'xls' || 'xlsx' => Icons.table_chart,
      'ppt' || 'pptx' => Icons.slideshow,
      'txt' => Icons.text_snippet,
      'zip' || 'rar' => Icons.folder_zip,
      _ => Icons.insert_drive_file,
    };
  }

  Color _getDocumentColor(String type) {
    return switch (type.toLowerCase()) {
      'pdf' => Colors.red,
      'doc' || 'docx' => Colors.blue,
      'xls' || 'xlsx' => Colors.green,
      'ppt' || 'pptx' => Colors.orange,
      _ => AppColors.primaryColor,
    };
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
