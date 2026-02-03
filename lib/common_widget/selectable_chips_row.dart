import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../utils/app_textstyle_su.dart';

class SelectableChipsRow extends StatelessWidget {
  final List<String> options;
  final String selectedValue;
  final ValueChanged<String> onSelected;
  final bool nonSelectableFirst;

  const SelectableChipsRow({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
    this.nonSelectableFirst = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.lightGrayBorderColor, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: options.asMap().entries.map((entry) {
          final index = entry.key;
          final option = entry.value;

          final isSelectable = !(nonSelectableFirst && index == 0);
          final isSelected = option == selectedValue;

          return GestureDetector(
            onTap: isSelectable
                ? () {
              onSelected(option);
            }
                : null,
            child: Container(
              alignment: Alignment.center,
              height: 42.h,
              width: index == 0 ? 86.w : null,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected ? AppColors.primaryColor : Colors.transparent,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                option,
                style: AppTextStyleSU.regular14(
                  isSelectable
                      ? (isSelected
                      ? AppColors.primaryColor
                      : AppColors.primaryText)
                      : AppColors.primaryColor,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
