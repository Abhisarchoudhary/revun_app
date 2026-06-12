import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ---------------------------------------------------------------------------
// Equifax Badge
// ---------------------------------------------------------------------------

class EquifaxBadge extends StatelessWidget {
  const EquifaxBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/temp_images/Revun Tenant Powered By (1).jpg',
      height: 39.h,
      fit: BoxFit.contain,
    );
  }
}
