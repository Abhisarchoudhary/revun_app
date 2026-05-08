import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class CommonDropdown extends StatelessWidget {
  final List<String> options;
  final String? selectedValue;
  final String hintText;
  final ValueChanged<String> onChanged;
  final MainAxisAlignment mainAxisAlignment;
  final EdgeInsetsGeometry padding;
  final bool spacer;
  final double? height;
  final Widget Function(String value, bool isSelected)? itemBuilder;

  const CommonDropdown({
    super.key,
    required this.options,
    required this.onChanged,
    required this.selectedValue,
    this.hintText = 'Select',
    this.mainAxisAlignment = MainAxisAlignment.end,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.spacer = false,
    this.height,
    this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final LayerLink layerLink = LayerLink();
    final GlobalKey dropdownKey = GlobalKey();
    OverlayEntry? overlayEntry;

    void removeDropdown() {
      overlayEntry?.remove();
      overlayEntry = null;
    }

    void toggleDropdown() {
      if (overlayEntry == null) {
        final renderBox =
            dropdownKey.currentContext?.findRenderObject() as RenderBox?;
        final dropdownWidth = renderBox?.size.width ?? 200;

        overlayEntry = OverlayEntry(
          builder: (context) {
            return Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: removeDropdown,
                child: Stack(
                  children: [
                    CompositedTransformFollower(
                      link: layerLink,
                      offset: const Offset(0, 35),
                      showWhenUnlinked: false,
                      child: Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: dropdownWidth,
                          constraints: const BoxConstraints(maxHeight: 250),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (context, index) {
                              final item = options[index];
                              final isSelected = selectedValue == item;

                              return Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color:
                                      isSelected
                                          ? AppColors.newPrimaryColor
                                          : AppColors.textWhiteColor,
                                ),
                                child: InkWell(
                                  onTap: () {
                                    onChanged(item);
                                    removeDropdown();
                                  },
                                  child:
                                      (itemBuilder != null)
                                          ? itemBuilder!(item, isSelected)
                                          : Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 12,
                                            ),
                                            child: Text(
                                              item,
                                              style: AppTextStyleSU.regular16(
                                                isSelected
                                                    ? AppColors.textWhiteColor
                                                    : AppColors.primaryColor,
                                              ),
                                            ),
                                          ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );

        Overlay.of(context).insert(overlayEntry!);
      } else {
        removeDropdown();
      }
    }

    return CompositedTransformTarget(
      link: layerLink,
      child: GestureDetector(
        key: dropdownKey,
        onTap: toggleDropdown,
        child: Container(
          padding: padding,
          height: height,
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.backButtonBorderColor,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: mainAxisAlignment,
            children: [
              Text(
                selectedValue ?? hintText,
                style: AppTextStyleSU.regular16(
                  selectedValue == null ? Colors.grey : Colors.black,
                ),
              ),
              if (spacer) ...[Spacer()],
              10.horizontalSpace,
              Icon(Icons.keyboard_arrow_down, color: AppColors.lightText),
            ],
          ),
        ),
      ),
    );
  }
}
