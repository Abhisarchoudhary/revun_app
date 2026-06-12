import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class SwipeToRefinance extends StatefulWidget {
  final bool enabled;
  final VoidCallback onComplete;
  final String? label;

  const SwipeToRefinance({
    super.key,
    required this.enabled,
    required this.onComplete,
    this.label,
  });

  @override
  State<SwipeToRefinance> createState() => _SwipeToRefinanceState();
}

class _SwipeToRefinanceState extends State<SwipeToRefinance> {
  static const double _thumbSize = 50;
  double _dragX = 0;
  bool _completed = false;

  void _onUpdate(double maxDrag, double dx) {
    if (!widget.enabled || _completed) return;
    setState(() => _dragX = dx.clamp(0, maxDrag));
  }

  void _onEnd(double maxDrag) {
    if (!widget.enabled || _completed) return;
    if (_dragX >= maxDrag * 0.85) {
      setState(() {
        _dragX = maxDrag;
        _completed = true;
      });
      widget.onComplete();
    } else {
      setState(() => _dragX = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = !widget.enabled;
    return LayoutBuilder(
      builder: (ctx, c) {
        final width = c.maxWidth;
        final maxDrag = width - _thumbSize - 4.w;
        return SizedBox(
          height: 54.h,
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: 54.h,
                decoration: BoxDecoration(
                  color:
                      disabled
                          ? const Color(0xFFCBD2DC)
                          : AppColors.newPrimaryColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                alignment: Alignment.center,
                child: Padding(
                  padding: EdgeInsets.only(left: _thumbSize + 8.w),
                  child: Text(
                    widget.label ??
                        AppLocalizations.of(context).loanRefinanceSwipeToRefinance,
                    style: AppTextStyleSU.semiBold18(Colors.white),
                  ),
                ),
              ),
              Positioned(
                left: 2.w + _dragX,
                top: 2.h,
                bottom: 2.h,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate:
                      (d) => _onUpdate(maxDrag, _dragX + d.delta.dx),
                  onHorizontalDragEnd: (_) => _onEnd(maxDrag),
                  child: Container(
                    width: _thumbSize.w,
                    height: 50.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color:
                          disabled
                              ? const Color(0xFFCBD2DC)
                              : AppColors.newPrimaryColor,
                      size: 28.w,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
