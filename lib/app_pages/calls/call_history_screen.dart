import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

enum _CallDirection { incoming, outgoing, missed }

class _CallEntry {
  const _CallEntry(this.direction, {this.isVideo = false, this.duration});

  final _CallDirection direction;
  final bool isVideo;
  final String? duration;
}

class _CallSection {
  const _CallSection(this.date, this.entries);

  final String date;
  final List<_CallEntry> entries;
}

class CallHistoryScreen extends StatelessWidget {
  const CallHistoryScreen({super.key});

  // Static data for now — replace with call-log API when available.
  static const List<_CallSection> _sections = [
    _CallSection('Friday, 16 May', [
      _CallEntry(_CallDirection.incoming, duration: '1m 50s'),
      _CallEntry(_CallDirection.missed),
      _CallEntry(_CallDirection.outgoing, duration: '6m 05s'),
      _CallEntry(_CallDirection.incoming, isVideo: true, duration: '3m 00s'),
      _CallEntry(_CallDirection.missed),
    ]),
    _CallSection('Friday, 15 May', [
      _CallEntry(_CallDirection.outgoing, duration: '6m 05s'),
      _CallEntry(_CallDirection.incoming, duration: '3m 00s'),
      _CallEntry(_CallDirection.outgoing, duration: '6m 05s'),
      _CallEntry(_CallDirection.incoming, duration: '3m 00s'),
      _CallEntry(_CallDirection.incoming, duration: '3m 00s'),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CommonAppbar(title: 'Call history'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 42.h),
        children: [
          for (final section in _sections) ...[
            _dateHeader(section.date),
            for (final entry in section.entries) _CallLogItem(entry: entry),
          ],
        ],
      ),
    );
  }

  Widget _dateHeader(String date) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Text(
        date,
        style: AppTextStyleSU.semiBold16(AppColors.subTextColor),
      ),
    );
  }
}

class _CallLogItem extends StatelessWidget {
  const _CallLogItem({required this.entry});

  final _CallEntry entry;

  bool get _isMissed => entry.direction == _CallDirection.missed;

  String get _label {
    switch (entry.direction) {
      case _CallDirection.incoming:
        return 'Incoming';
      case _CallDirection.outgoing:
        return 'Outgoing';
      case _CallDirection.missed:
        return 'Missed';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          _leadingIcon(),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _label,
                  style: AppTextStyleSU.regular18(
                    _isMissed ? AppColors.errorColor : AppColors.primaryText,
                  ),
                ),
                if (entry.duration != null) ...[
                  6.verticalSpace,
                  Text(
                    entry.duration!,
                    style: AppTextStyleSU.regular16(AppColors.subTextColor),
                  ),
                ],
              ],
            ),
          ),
          _trailingIcon(),
        ],
      ),
    );
  }

  Widget _leadingIcon() {
    if (_isMissed) {
      return SvgIcon(
        assetPath:
            entry.isVideo ? ImagePath.missed_video_call : ImagePath.missed_call,
        color: AppColors.errorColor,
        height: 28.h,
        width: 28.w,
      );
    }

    final icon = SvgPicture.string(
      entry.isVideo
          ? '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.75796 13.5877L10.9336 10.4121" stroke="#001D3D" stroke-width="1.28571" stroke-miterlimit="10" stroke-linecap="round"/>
<path d="M7.63867 10.7959L7.63931 13.2951C7.6394 13.4046 7.68292 13.5095 7.76032 13.5869C7.83772 13.6643 7.94268 13.7079 8.05214 13.708L10.5514 13.7086" stroke="#001D3D" stroke-width="1.28571" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11.9997 6H6.69585C6.2712 6 5.85072 6.08376 5.45848 6.24648C5.06625 6.40921 4.70996 6.6477 4.41003 6.9483C4.11009 7.24891 3.87239 7.60572 3.71054 7.99832C3.54868 8.39091 3.46586 8.81158 3.4668 9.23623V14.771C3.4668 15.6274 3.80701 16.4487 4.41257 17.0542C4.71241 17.3541 5.06838 17.5919 5.46015 17.7542C5.85191 17.9165 6.2718 18 6.69585 18H11.9997C12.8561 18 13.6775 17.6598 14.283 17.0542C14.8886 16.4487 15.2288 15.6274 15.2288 14.771V9.23713C15.23 8.81237 15.1473 8.39155 14.9855 7.9988C14.8238 7.60605 14.5861 7.24908 14.2861 6.94836C13.9862 6.64763 13.6298 6.40906 13.2374 6.24633C12.8451 6.08359 12.4245 5.99988 11.9997 6ZM20.5327 9.6988V14.3111C20.5327 14.5356 20.4689 14.7566 20.3485 14.947C20.2267 15.138 20.0541 15.2913 19.85 15.3898C19.6474 15.4913 19.4191 15.53 19.1943 15.5012C18.9728 15.4746 18.7626 15.3883 18.5863 15.2515L15.6896 12.9269C15.5504 12.8125 15.4379 12.669 15.3599 12.5066C15.2819 12.3442 15.2402 12.1667 15.2378 11.9865C15.2378 11.8069 15.2782 11.6308 15.3572 11.4701C15.4399 11.3192 15.553 11.1871 15.6896 11.082L18.5863 8.77635C18.7626 8.63896 18.9732 8.5526 19.1952 8.52665C19.4198 8.4979 19.6479 8.53653 19.85 8.63802C20.0515 8.73354 20.2221 8.8835 20.3428 9.07097C20.4634 9.25843 20.5292 9.4759 20.5327 9.6988Z" stroke="#001D3D" stroke-width="1.28571" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''
          : '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.61231 11.0273L9.2466 9.26734C9.40896 9.08956 9.52381 8.86792 9.57904 8.62577C9.63428 8.38361 9.62786 8.12989 9.56046 7.89134C9.44593 7.48553 9.34475 7.0755 9.25712 6.662C9.18531 6.3 8.89003 6 8.54584 6H7.61231C6.92517 6 6.35997 6.60267 6.4355 7.33867C7.00874 12.9333 11.1341 17.3753 16.3285 17.9927C17.0119 18.074 17.5716 17.466 17.5716 16.726V15.7193C17.5716 15.35 17.2918 15.046 16.9538 14.9793C16.5822 14.9015 16.2155 14.7994 15.8556 14.6733C15.3808 14.5107 14.8533 14.6253 14.5011 15.004L12.9033 16.7253M13.692 10.1793L16.9525 6.668M16.3335 10.4707C15.5566 10.544 13.8282 10.8833 13.4332 10.4573C13.0383 10.0327 13.354 8.17134 13.4215 7.33467" stroke="#001D3D" stroke-width="1.28571" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
      color: AppColors.primaryText,
      height: 24.h,
      width: 24.w,
    );

    // Outgoing reuses the received-arrow glyph rotated 180°.
    if (entry.direction == _CallDirection.outgoing && !entry.isVideo) {
      return Transform.rotate(angle: math.pi, child: icon);
    }
    return icon;
  }

  Widget _trailingIcon() {
    if (_isMissed) {
      return SvgIcon(
        assetPath: ImagePath.callIcon,
        color: AppColors.primaryColor,
        height: 20.h,
        width: 20.w,
      );
    }
    return SvgPicture.string(
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 7L15 12L10 17" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
    );
  }
}
