import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AutoPaySuccessScreen extends StatefulWidget {
  final String message;
  final String submessage;
  final bool paidCurrentDues;
  final VoidCallback? onComplete;

  const AutoPaySuccessScreen({
    super.key,
    required this.message,
    required this.submessage,
    this.paidCurrentDues = false,
    this.onComplete,
  });

  @override
  State<AutoPaySuccessScreen> createState() => _AutoPaySuccessScreenState();
}

class _AutoPaySuccessScreenState extends State<AutoPaySuccessScreen> {
  Timer? _redirectTimer;

  @override
  void initState() {
    super.initState();
    if (widget.onComplete != null) {
      _redirectTimer = Timer(const Duration(milliseconds: 1800), () {
        if (mounted) widget.onComplete!();
      });
    }
  }

  @override
  void dispose() {
    _redirectTimer?.cancel();
    super.dispose();
  }

  static const _checkIcon =
      '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<circle cx="24" cy="24" r="22" stroke="#5EA500" stroke-width="2"/>
<path d="M15 24L21 30L33 18" stroke="#5EA500" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: ''),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.string(_checkIcon, width: 48.w, height: 48.w),
              20.verticalSpace,
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: AppTextStyleSU.bold(const Color(0xFF5EA500), 20),
              ),
              12.verticalSpace,
              Text(
                widget.submessage,
                textAlign: TextAlign.center,
                style: AppTextStyleSU.regular16(
                  const Color(0xFF5EA500),
                ).copyWith(height: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
