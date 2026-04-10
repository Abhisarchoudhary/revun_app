part of '../personal_information_view.dart';

class MyAccountTextField extends StatefulWidget {
  final String? labelText;
  final Widget? labelWidget;
  final Widget? labelSpace;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final bool? isEnabled;
  final double? labelTextSize;
  final TextEditingController? controller;
  final String? initialValue;
  final TextInputType keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final bool? hasError;
  final TextCapitalization textCapitalization;
  final bool showCalendarIcon; // 👈 flag to show/hide
  final String? hintText; // 👈 hint when empty
  final TextStyle? hintStyle; // 👈 hint style
  final VoidCallback? onCalendarTap; // 👈 callback for calendar tap
  final FocusNode? focusNode; // 👈 focus node for focus management
  final TextInputAction? textInputAction;
  final Function(String)?
  onSubmitted; // 👈 Changed from onFieldSubmitted to onSubmitted
  final Color? backgroundColor; // 👈 background color for the text field
  final Color? borderColor; // 👈 border color for the text field

  const MyAccountTextField({
    super.key,
    this.labelText,
    this.labelWidget,
    this.labelSpace,
    this.onChanged,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.labelTextSize,
    this.suffixIcon,
    this.prefixIcon,
    this.isEnabled = true,
    this.controller,
    this.initialValue,
    this.keyboardType = TextInputType.text,
    this.readOnly = false,
    this.onTap,
    this.hasError,
    this.showCalendarIcon = false, // 👈 default off
    this.hintText, // 👈 optional
    this.hintStyle,
    this.onCalendarTap,
    this.focusNode,
    this.textInputAction,
    this.onSubmitted, // 👈 optional focus node
    this.backgroundColor, // 👈 optional background color
    this.borderColor, // 👈 optional border color
  }) : assert(
         labelText != null || labelWidget != null,
         'Either labelText or labelWidget must be provided',
       );

  @override
  State<MyAccountTextField> createState() => _MyAccountTextFieldState();
}

class _MyAccountTextFieldState extends State<MyAccountTextField> {
  TextEditingController? _internalController;

  @override
  void initState() {
    super.initState();
    // Create internal controller only if no external controller is provided
    // and we have an initial value
    if (widget.controller == null && widget.initialValue != null) {
      _internalController = _createControllerWithFormattedText(
        widget.initialValue,
        widget.inputFormatters,
      );
    }

    // Add listener to external controller to trigger rebuilds for border color
    if (widget.controller != null) {
      widget.controller!.addListener(_onTextChanged);
    }
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {
        // This will trigger a rebuild to update border color
      });
    }
  }

  @override
  void didUpdateWidget(MyAccountTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Handle controller changes
    if (widget.controller == null && oldWidget.controller != null) {
      // External controller was removed, remove listener and create internal if needed
      oldWidget.controller!.removeListener(_onTextChanged);
      if (widget.initialValue != null && _internalController == null) {
        _internalController = _createControllerWithFormattedText(
          widget.initialValue,
          widget.inputFormatters,
        );
      }
    } else if (widget.controller != null && oldWidget.controller == null) {
      // External controller was added, add listener and dispose internal
      widget.controller!.addListener(_onTextChanged);
      _internalController?.dispose();
      _internalController = null;
    } else if (widget.controller != oldWidget.controller &&
        widget.controller != null) {
      // Controller changed, update listener
      oldWidget.controller?.removeListener(_onTextChanged);
      widget.controller!.addListener(_onTextChanged);
    }

    // Update internal controller text if initial value changed and we're using internal controller
    if (widget.controller == null &&
        widget.initialValue != oldWidget.initialValue &&
        _internalController != null) {
      final newText = widget.initialValue ?? '';
      // Only update if the text is actually different to avoid cursor issues
      if (_internalController!.text != newText) {
        // Preserve cursor position if possible
        final selection = _internalController!.selection;
        _internalController!.text = newText;

        // Try to maintain cursor position, but ensure it's within bounds
        if (selection.isValid && selection.baseOffset <= newText.length) {
          _internalController!.selection = TextSelection.fromPosition(
            TextPosition(offset: selection.baseOffset.clamp(0, newText.length)),
          );
        } else {
          // Place cursor at the end if previous position is invalid
          _internalController!.selection = TextSelection.fromPosition(
            TextPosition(offset: newText.length),
          );
        }
      }
    }

    // If initial value changed and we don't have an internal controller yet, create one
    if (widget.controller == null &&
        widget.initialValue != null &&
        oldWidget.initialValue != widget.initialValue &&
        _internalController == null) {
      _internalController = _createControllerWithFormattedText(
        widget.initialValue,
        widget.inputFormatters,
      );
    }
  }

  @override
  void dispose() {
    // Remove listener from external controller
    if (widget.controller != null) {
      widget.controller!.removeListener(_onTextChanged);
    }
    _internalController?.dispose();
    super.dispose();
  }

  TextEditingController get _effectiveController {
    return widget.controller ?? _internalController ?? TextEditingController();
  }

  static TextEditingController _createControllerWithFormattedText(
    String? initialValue,
    List<TextInputFormatter>? inputFormatters,
  ) {
    if (initialValue == null) {
      return TextEditingController();
    }

    String formattedText = initialValue;

    // Apply input formatters to the initial value
    if (inputFormatters != null) {
      for (final formatter in inputFormatters) {
        final newValue = formatter.formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(text: formattedText),
        );
        formattedText = newValue.text;
      }
    }

    return TextEditingController(text: formattedText);
  }

  @override
  Widget build(BuildContext context) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(
        color:
            widget.borderColor ??
            (widget.hasError == true
                ? AppColors.errorColor
                : AppColors.backButtonBorderColor),
        width: 1.5,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        widget.labelWidget ??
            Text(
              widget.labelText ?? '',
              style: AppTextStyleSU.regular(
                AppColors.subTextColor2,
                widget.labelTextSize ?? 12,
              ),
            ),
        widget.labelSpace ?? 4.verticalSpace,
        TextField(
          onTap: widget.onTap,
          readOnly: widget.readOnly,
          textCapitalization: widget.textCapitalization,
          controller: _effectiveController,
          focusNode: widget.focusNode,
          textInputAction: widget.textInputAction,
          onSubmitted: widget.onSubmitted,
          enabled: widget.isEnabled,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          keyboardType: widget.keyboardType,
          style: AppTextStyleSU.regular18(
            widget.isEnabled == false
                ? AppColors.buttonDisabledColor
                : AppColors.primaryText,
          ),
          decoration: InputDecoration(
            border: border,
            disabledBorder: border,
            focusedBorder: border,
            enabledBorder: border,
            errorBorder: border,
            focusedErrorBorder: border,
            suffixIcon: widget.suffixIcon,
            // suffixIconConstraints: BoxConstraints(
            //   maxHeight: 24.h,
            //   maxWidth: 24.w,
            // ),
            prefixIcon:
                widget.showCalendarIcon
                    ? Padding(
                      padding: EdgeInsets.only(left: 16.w, right: 20.w),
                      child: GestureDetector(
                        onTap: widget.onCalendarTap,
                        child: SvgPicture.asset(
                          "assets/svg_icons/rented_calender.svg",
                          fit: BoxFit.scaleDown,
                        ),
                      ),
                    )
                    : widget.prefixIcon,
            // prefixIcon: widget.prefixIcon,
            filled: widget.backgroundColor != null || widget.isEnabled == false,
            fillColor:
                widget.backgroundColor ??
                (widget.isEnabled == false ? AppColors.fieldBorderColor : null),
            hintText: widget.hintText,
            // 👈 will show "Choose date"
            hintStyle:
                widget.hintStyle ??
                AppTextStyleSU.regular18(AppColors.lightText),
          ),

          // decoration: InputDecoration(
          //   border: border,
          //   disabledBorder: border,
          //   focusedBorder: border,
          //   enabledBorder: border,
          //   errorBorder: border,
          //   focusedErrorBorder: border,
          //   suffixIcon: widget.suffixIcon,
          //   prefixIcon: widget.prefixIcon,
          //   filled: true,
          //   fillColor:
          //       widget.isEnabled == false
          //           ? AppColors.backButtonBorderColor
          //           : null,
          // ),
        ),
      ],
    );
  }
}
