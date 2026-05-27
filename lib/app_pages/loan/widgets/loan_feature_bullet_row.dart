import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class LoanFeatureBulletRow extends StatelessWidget {
  final String iconSvg;
  final String title;
  final String description;

  const LoanFeatureBulletRow({
    super.key,
    required this.iconSvg,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48.w,
            height: 48.w,
            child: SvgPicture.string(iconSvg, fit: BoxFit.contain),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                ),
                4.verticalSpace,
                Text(
                  description,
                  style: AppTextStyleSU.regular14(
                    AppColors.subTextColor,
                  ).copyWith(height: 27 / 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LoanBulletIcons {
  static const String home =
      '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M27.0009 32.9947V24.9959C27.0009 24.7308 26.8955 24.4765 26.708 24.2889C26.5204 24.1014 26.266 23.9961 26.0008 23.9961H22.0002C21.7349 23.9961 21.4805 24.1014 21.2929 24.2889C21.1054 24.4765 21 24.7308 21 24.9959V32.9947" stroke="#176FEB" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15 21.9968C14.9999 21.7059 15.0633 21.4185 15.1858 21.1546C15.3083 20.8908 15.4869 20.6568 15.7091 20.469L22.7102 14.4709C23.0712 14.1659 23.5286 13.9985 24.0014 13.9985C24.4741 13.9985 24.9315 14.1659 25.2926 14.4709L32.2936 20.469C32.5159 20.6568 32.6944 20.8908 32.8169 21.1546C32.9394 21.4185 33.0028 21.7059 33.0027 21.9968V30.9954C33.0027 31.5258 32.792 32.0344 32.4168 32.4094C32.0417 32.7845 31.5329 32.9951 31.0024 32.9951H17.0003C16.4698 32.9951 15.961 32.7845 15.5859 32.4094C15.2107 32.0344 15 31.5258 15 30.9954V21.9968Z" stroke="#176FEB" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String warning =
      '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M33.7315 29.9955L25.7302 15.9976C25.5558 15.6899 25.3028 15.4339 24.9971 15.2558C24.6913 15.0777 24.3438 14.9839 23.99 14.9839C23.6361 14.9839 23.2886 15.0777 22.9829 15.2558C22.6772 15.4339 22.4242 15.6899 22.2497 15.9976L14.2485 29.9955C14.0722 30.3008 13.9797 30.6473 13.9805 30.9999C13.9813 31.3524 14.0753 31.6985 14.253 32.003C14.4306 32.3076 14.6857 32.5597 14.9923 32.7339C15.2989 32.9081 15.6461 32.9982 15.9988 32.9951H32.0012C32.3521 32.9947 32.6968 32.902 33.0006 32.7264C33.3044 32.5507 33.5566 32.2983 33.732 31.9943C33.9073 31.6904 33.9995 31.3457 33.9994 30.9948C33.9994 30.644 33.9069 30.2994 33.7315 29.9955Z" stroke="#176FEB" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24 20.9966V24.9966" stroke="#176FEB" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24 28.9956H24.01" stroke="#176FEB" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String shield =
      '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M32.0024 24.9963C32.0024 29.9956 28.5019 32.4952 24.3413 33.945C24.1234 34.0188 23.8867 34.0153 23.6712 33.935C19.5005 32.4952 16 29.9956 16 24.9963V17.9974C16 17.7322 16.1054 17.4779 16.2929 17.2904C16.4805 17.1029 16.7349 16.9976 17.0002 16.9976C19.0005 16.9976 21.5008 15.7977 23.2411 14.278C23.453 14.097 23.7225 13.9976 24.0012 13.9976C24.2799 13.9976 24.5494 14.097 24.7613 14.278C26.5116 15.8077 29.002 16.9976 31.0023 16.9976C31.2675 16.9976 31.5219 17.1029 31.7095 17.2904C31.897 17.4779 32.0024 17.7322 32.0024 17.9974V24.9963Z" stroke="#176FEB" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String docCheck =
      '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M27.0017 13.9976H18.0003C17.4698 13.9976 16.961 14.2082 16.5859 14.5833C16.2107 14.9583 16 15.4669 16 15.9973V31.9948C16 32.5252 16.2107 33.0338 16.5859 33.4088C16.961 33.7839 17.4698 33.9945 18.0003 33.9945H30.0021C30.5326 33.9945 31.0414 33.7839 31.4165 33.4088C31.7917 33.0338 32.0024 32.5252 32.0024 31.9948V18.9968L27.0017 13.9976Z" stroke="#176FEB" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M26.0039 13.9976V17.9976C26.0039 18.528 26.2147 19.0367 26.5899 19.4118C26.9651 19.7868 27.4739 19.9976 28.0045 19.9976H32.0057" stroke="#176FEB" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M21 26.9961L23.0006 28.9961L27.0018 24.9961" stroke="#176FEB" stroke-width="1.9997" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';
}
