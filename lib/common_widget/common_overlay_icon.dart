import 'package:flutter/material.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class CommonOverlayIcon extends StatelessWidget {
  final String iconPath;
  final VoidCallback? onTap;
  final double size;
  final Color? backgroundColor;
  final Color? iconColor;
  final EdgeInsets padding;

  const CommonOverlayIcon({
    super.key,
    required this.iconPath,
    this.onTap,
    this.size = 30,
    this.backgroundColor,
    this.iconColor,
    this.padding = const EdgeInsets.all(7),
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = Container(
      height: size,
      width: size,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.black.withOpacity(0.3), // default fallback
        borderRadius: BorderRadius.circular(100),
      ),
      child: SvgIcon(assetPath: iconPath,color: iconColor,),
    );

    return GestureDetector(onTap: onTap, child: iconWidget);
  }
}
