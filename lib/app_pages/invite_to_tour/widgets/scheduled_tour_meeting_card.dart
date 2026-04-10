import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class ScheduledTourMeetingCard extends StatelessWidget {
  final String description;
  final String format;
  final String date;
  final String time;
  final List<String> participantImages;
  final VoidCallback? onJoinTour;

  const ScheduledTourMeetingCard({
    super.key,
    required this.description,
    required this.format,
    required this.date,
    required this.time,
    this.participantImages = const [],
    this.onJoinTour,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 302,
      height: 314,
      child: Stack(
        children: [
          Positioned(
            top: 17,
            child: SvgPicture.string(
              '''<svg width="6" height="11" viewBox="0 0 6 11" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M0.378636 6.30013C-0.126212 5.87804 -0.126212 5.12196 0.378636 4.69987L6 0L6 11L0.378636 6.30013Z" fill="#F6F7F8"/>
</svg>
''',
            ),
          ),
          Positioned(
            left: 6,
            child: Container(
              constraints: BoxConstraints(maxWidth: 296.w),
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: AppColors.dividerColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [_buildContent(), _buildJoinButton()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Container(
      padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 16.h, bottom: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Scheduled Tour Meeting',
            style: AppTextStyleSU.bold18(AppColors.primaryText),
          ),
          20.verticalSpace,
          _buildInfoRow('Description', description),
          18.verticalSpace,
          _buildInfoRow('Format', format),
          18.verticalSpace,
          _buildInfoRow('Date', date),
          18.verticalSpace,
          _buildInfoRow('Time', time),
          18.verticalSpace,
          _buildParticipantsRow(),
          13.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyleSU.regular14(AppColors.secondaryText),
          ),
        ),
        SizedBox(
          width: 140.w,
          child: Text(
            value,
            style: AppTextStyleSU.regular16(AppColors.primaryText),
          ),
        ),
      ],
    );
  }

  Widget _buildParticipantsRow() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Participants',
            style: AppTextStyleSU.regular14(AppColors.secondaryText),
          ),
        ),
        SizedBox(width: 140.w, child: _buildParticipantAvatars()),
      ],
    );
  }

  Widget _buildParticipantAvatars() {
    if (participantImages.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 40.r,
      child: Stack(
        clipBehavior: Clip.none,
        children: List.generate(
          participantImages.length,
          (index) => Positioned(
            left: index * 32.w,
            child: CircleAvatar(
              radius: 20.r,
              backgroundImage: AssetImage(participantImages[index]),
              backgroundColor: AppColors.dividerColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJoinButton() {
    return GestureDetector(
      onTap: onJoinTour,
      child: Container(
        height: 36.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              AppColors.newPrimaryColor,
              AppColors.newPrimaryColor,
              Color(0xFF85AFFF),
            ],
            stops: [0.0, 0.547, 1.0],
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        alignment: Alignment.center,
        child: Text('Join Tour', style: AppTextStyleSU.bold16(Colors.white)),
      ),
    );
  }
}
