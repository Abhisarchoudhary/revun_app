import 'package:flutter/material.dart';

class AppDropdown<T> extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;
  final Widget? prefixIcon;
  final bool enabled;
  final EdgeInsetsGeometry? contentPadding;
  final double? borderRadius;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedColor;
  final TextStyle? style;
  final TextStyle? hintStyle;
  final TextStyle? labelStyle;
  final TextStyle? errorStyle;

  // 🔽 New customization parameters
  final double? itemHeight;
  final double? dropdownWidth;
  final double? menuMaxHeight;
  final EdgeInsetsGeometry? dropdownPadding;
  final int? dropdownElevation;
  final BoxDecoration? dropdownDecoration;

  const AppDropdown({
    super.key,
    required this.items,
    this.labelText,
    this.hintText,
    this.value,
    this.onChanged,
    this.validator,
    this.prefixIcon,
    this.enabled = true,
    this.contentPadding,
    this.borderRadius,
    this.fillColor,
    this.borderColor,
    this.focusedColor,
    this.style,
    this.hintStyle,
    this.labelStyle,
    this.errorStyle,
    this.itemHeight,
    this.dropdownWidth,
    this.menuMaxHeight,
    this.dropdownPadding,
    this.dropdownElevation,
    this.dropdownDecoration,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: enabled ? onChanged : null,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: style ?? const TextStyle(fontSize: 16),
      itemHeight: itemHeight,
      menuMaxHeight: menuMaxHeight,
      dropdownColor: dropdownDecoration?.color,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: labelStyle,
        hintText: hintText,
        hintStyle: hintStyle ?? TextStyle(color: const Color(0xFFBBCFEE), fontSize: 14),
        prefixIcon: prefixIcon,
        contentPadding: contentPadding ?? const EdgeInsets.symmetric(horizontal: 16),
        filled: true,
        fillColor: fillColor ?? Colors.white,
        errorStyle: errorStyle ?? TextStyle(color: Theme.of(context).colorScheme.error),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 8),
          borderSide: BorderSide(
            color: borderColor ?? Theme.of(context).primaryColor.withOpacity(0.4),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 8),
          borderSide: BorderSide(
            color: focusedColor ?? Theme.of(context).primaryColor,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 8),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 8),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 1.5,
          ),
        ),
      ),
      // dropdownMenuDecoration: dropdownDecoration,
      alignment: AlignmentDirectional.centerStart,
      elevation: dropdownElevation ?? 8,
      isDense: true,
      isExpanded: true,
    );
  }
}

