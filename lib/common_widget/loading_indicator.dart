import 'package:flutter/cupertino.dart';
import 'package:rypm_app/theme/app_colors.dart';

class LoadingIndicator extends StatelessWidget {
  final double? width;
  final double? height;
  final Color? color;
  final double? radius;
  final bool animating;

  const LoadingIndicator({
    super.key,
    this.width,
    this.height,
    this.color,
    this.radius,
    this.animating = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? 24,
      height: height ?? 24,
      child: CupertinoActivityIndicator(
        color: color ?? AppColors.textWhiteColor,
        radius: radius ?? 12,
        animating: animating,
      ),
    );
  }
}
