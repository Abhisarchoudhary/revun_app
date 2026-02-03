import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class CustomExpandable extends StatefulWidget {
  final String title;
  final Widget? leading;
  final Widget? trailing;
  final List<Widget> children;
  bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;

  CustomExpandable({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
    this.children = const [],
    this.initiallyExpanded = false,
    this.onExpansionChanged,
  });

  @override
  State<CustomExpandable> createState() => _CustomExpandableState();
}

class _CustomExpandableState extends State<CustomExpandable> {
  // late bool widget.initiallyExpanded;

  @override
  void initState() {
    super.initState();
    widget.initiallyExpanded = widget.initiallyExpanded;
  }

  @override
  void didChangeDependencies() {
    // if (widget.initiallyExpanded) {
    //   WidgetsBinding.instance.addPostFrameCallback((_) {
    //     _toggle();
    //   });
    // }
    super.didChangeDependencies();
  }
  void _toggle() {
    setState(() => widget.initiallyExpanded = !widget.initiallyExpanded);
    widget.onExpansionChanged?.call(widget.initiallyExpanded);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: _toggle,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                if (widget.leading != null) widget.leading!,
                if (widget.leading != null) 12.horizontalSpace,
                Expanded(
                  child: Text(
                    widget.title,
                    style: widget.initiallyExpanded
                        ? AppTextStyleSU.semiBold18(AppColors.primaryText)
                        : AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                ),
                widget.trailing ??
                    Container(
                      height: 40.h,
                      width: 40.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        color: widget.initiallyExpanded
                            ? AppColors.fieldBorderColor
                            : null,
                        // border: Border.all(color: AppColors.fieldBorderColor),
                      ),
                      child: Icon(
                        widget.initiallyExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        size: 20.sp,
                      ),
                    ),
              ],
            ),
          ),
        ),
        widget.initiallyExpanded
            ? Column(children: widget.children)
            : const SizedBox.shrink(),

        // AnimatedCrossFade(
        //   duration: const Duration(milliseconds: 250),
        //   crossFadeState: widget.initiallyExpanded
        //       ? CrossFadeState.showFirst
        //       : CrossFadeState.showSecond,
        //   firstChild: Column(children: widget.children),
        //   secondChild: const SizedBox.shrink(),
        // ),
      ],
    );
  }
}
