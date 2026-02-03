import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class AppTextField extends StatefulWidget {
  final String? labelText;
  final String? hintText;
  final bool isPassword;
  final bool autoFocus;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Function(String)? onChanged;
  final Function(String)? onSubmitted;
  final VoidCallback? onTap;
  final VoidCallback? onEditingComplete;
  final bool readOnly;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool? enabled;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final TextCapitalization? textCapitalization;
  final FocusNode? focusNode;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? style;
  final TextStyle? labelStyle;
  final TextStyle? hintStyle;
  final TextStyle? errorStyle;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedColor;
  final bool? filled;
  final double? borderRadius;
  final BoxConstraints? prefixIconConstraints;
  final TextAlign textAlign;

  const AppTextField({
    super.key,
    this.labelText,
    this.hintText,
    this.isPassword = false,
    this.autoFocus = false,
    this.controller,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.onEditingComplete,
    this.readOnly = false,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.enabled = true,
    this.validator,
    this.textInputAction,
    this.textCapitalization,
    this.focusNode,
    this.contentPadding,
    this.style,
    this.labelStyle,
    this.hintStyle,
    this.errorStyle,
    this.borderColor,
    this.focusedColor,
    this.fillColor,
    this.filled,
    this.borderRadius,
    this.prefixIconConstraints,
    this.textAlign = TextAlign.left,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscureText = true;

  bool get _hasText => widget.controller?.text.isNotEmpty ?? false;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {}); // rebuild to update focused border style
  }

  @override
  Widget build(BuildContext context) {
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
      borderSide: BorderSide(
        color: widget.focusedColor ?? Theme.of(context).primaryColor,
        width: 1.5,
      ),
    );

    final defaultBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
      borderSide: BorderSide(
        color:
            widget.borderColor ??
            Theme.of(context).primaryColor.withOpacity(0.4),
      ),
    );

    return TextFormField(
      autofocus: widget.autoFocus,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: widget.controller,
      obscureText: widget.isPassword ? _obscureText : false,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      onTap: widget.onTap,
      readOnly: widget.readOnly,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
      enabled: widget.enabled,
      validator: widget.validator,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization ?? TextCapitalization.none,
      focusNode: widget.focusNode,
      textAlign: widget.textAlign,
      style: widget.style ?? const TextStyle(fontSize: 16),
      obscuringCharacter: '⬤',
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        hintStyle: widget.hintStyle ?? const TextStyle(color: Color(0xFF99A1AF), fontSize: 14),
        prefixIcon: widget.prefixIcon,
        prefixIconConstraints: widget.prefixIconConstraints,
        suffixIcon: widget.isPassword
            ? IconButton(
          icon: SvgIcon(
            assetPath: _obscureText ? ImagePath.eyeVisibilityOffIcon : ImagePath.eyeVisibilityIcon,
            color: AppColors.activeBorderColor,
          ),
          onPressed: () {
            setState(() {
              _obscureText = !_obscureText;
            });
          },
        )
            : widget.suffixIcon,
        contentPadding: widget.contentPadding ?? const EdgeInsets.symmetric(horizontal: 16),
        labelStyle: widget.labelStyle,
        errorStyle: widget.errorStyle ?? TextStyle(color: Theme.of(context).colorScheme.error),
        fillColor: widget.fillColor ?? Colors.white,
        filled: widget.filled ?? true,
        border: defaultBorder,
        enabledBorder: _hasText ? focusedBorder : defaultBorder,
        focusedBorder: focusedBorder,
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius ?? 8),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
