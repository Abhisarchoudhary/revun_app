import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:rypm_app/theme/app_colors.dart';

class PlaceDetailsWidget extends StatelessWidget {
  const PlaceDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DraggableScrollableSheet(
        initialChildSize: 0.1,
        minChildSize: 0.1,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
              child: Container(
                decoration: const BoxDecoration(
                  // color: AppColors.iconOverlayColor,
                  color: AppColors.popUpBGColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
