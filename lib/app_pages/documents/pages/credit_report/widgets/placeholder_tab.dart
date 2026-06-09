import 'package:flutter/material.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

// ---------------------------------------------------------------------------
// Placeholder Tab
// ---------------------------------------------------------------------------

class PlaceholderTab extends StatelessWidget {
  final String title;

  const PlaceholderTab({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$title\nComing Soon',
        textAlign: TextAlign.center,
        style: AppTextStyleSU.regular16(AppColors.textSecondary),
      ),
    );
  }
}
