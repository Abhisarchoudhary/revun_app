import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// A toolbar that appears above the keyboard with Skip and Next buttons.
///
/// Tracks a list of [FocusNode]s and moves focus between them.
/// When the last field is reached, [onDone] is called.
///
/// Usage:
/// ```dart
/// KeyboardToolbar(
///   focusNodes: [firstNameFocus, lastNameFocus, emailFocus, phoneFocus],
///   onDone: () => _submitForm(),
/// )
/// ```
class KeyboardToolbar extends StatefulWidget {
  /// Ordered list of focus nodes for form fields.
  final List<FocusNode> focusNodes;

  /// Called when "Next" is tapped on the last field, or when "Skip" skips past the last.
  final VoidCallback? onDone;

  /// Label for the skip button.
  final String skipLabel;

  /// Label for the next/done button.
  final String nextLabel;

  /// Label shown when focused on the last field.
  final String doneLabel;

  /// When null, Skip is auto-hidden if there is a single focus node
  /// (Done-only mode) and shown otherwise.
  final bool? showSkip;

  /// Optional override for Skip/Next advance behavior. Called with the
  /// current focus index when not on the last field. When provided, the
  /// toolbar will NOT internally call `requestFocus` on the next node —
  /// the caller is responsible for advancing focus (useful when fields
  /// are rendered conditionally, e.g. one-at-a-time edit mode).
  final void Function(int currentIndex)? onAdvance;

  /// Optional explicit current index. When provided, overrides the
  /// internal focus-tracking — useful when the consumer manages edit
  /// state directly (e.g. one-at-a-time edit mode where focus changes
  /// may race with rebuilds).
  final int? currentIndex;

  /// Set this when the toolbar is placed in a Scaffold's
  /// [Scaffold.bottomNavigationBar]. Flutter pins the bottom bar to the very
  /// bottom of the screen and the keyboard covers it (on both platforms — even
  /// with Android adjustResize, which only insets the body). In that case the
  /// toolbar lifts itself by the keyboard inset so it floats above the keyboard.
  /// Leave false when the toolbar is a child of the body (Android adjustResize
  /// already shrinks the body, so only iOS needs the lift).
  final bool inBottomNavigationBar;

  /// Whether the Done/Next button on the last field is enabled. When false the
  /// button is greyed out and taps are ignored — used to require a valid field
  /// value before the toolbar can advance to the next screen. Only affects the
  /// last-field (Done) state; intermediate Next/Skip taps are unaffected.
  final bool doneEnabled;

  const KeyboardToolbar({
    super.key,
    required this.focusNodes,
    this.onDone,
    this.skipLabel = 'Skip',
    this.nextLabel = 'Next',
    this.doneLabel = 'Done',
    this.showSkip,
    this.onAdvance,
    this.currentIndex,
    this.inBottomNavigationBar = false,
    this.doneEnabled = true,
  });

  @override
  State<KeyboardToolbar> createState() => _KeyboardToolbarState();
}

class _KeyboardToolbarState extends State<KeyboardToolbar> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < widget.focusNodes.length; i++) {
      widget.focusNodes[i].addListener(_onFocusChanged);
      // Seed the index from whichever field already has focus, in case the
      // toolbar mounts after the field was focused (e.g. tapping the last
      // field directly) — otherwise it would wrongly show "Next" on the last.
      if (widget.focusNodes[i].hasFocus) {
        _currentIndex = i;
      }
    }
  }

  @override
  void dispose() {
    for (final node in widget.focusNodes) {
      node.removeListener(_onFocusChanged);
    }
    super.dispose();
  }

  void _onFocusChanged() {
    for (int i = 0; i < widget.focusNodes.length; i++) {
      if (widget.focusNodes[i].hasFocus) {
        if (_currentIndex != i) {
          setState(() => _currentIndex = i);
        }
        return;
      }
    }
  }

  int get _effectiveIndex => widget.currentIndex ?? _currentIndex;

  bool get _isLastField => _effectiveIndex >= widget.focusNodes.length - 1;

  void _onSkip() {
    if (_isLastField) {
      if (!widget.doneEnabled) return;
      _dismissKeyboard();
      widget.onDone?.call();
    } else if (widget.onAdvance != null) {
      widget.onAdvance!(_effectiveIndex);
    } else {
      final nextIndex = _effectiveIndex + 1;
      if (nextIndex < widget.focusNodes.length) {
        widget.focusNodes[nextIndex].requestFocus();
      }
    }
  }

  void _onNext() {
    if (_isLastField) {
      if (!widget.doneEnabled) return;
      _dismissKeyboard();
      widget.onDone?.call();
    } else if (widget.onAdvance != null) {
      widget.onAdvance!(_effectiveIndex);
    } else {
      final nextIndex = _effectiveIndex + 1;
      if (nextIndex < widget.focusNodes.length) {
        widget.focusNodes[nextIndex].requestFocus();
      }
    }
  }

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    // Android adjustResize shrinks the Scaffold *body* when the keyboard opens,
    // so a toolbar placed in the body sits above the keyboard for free; only
    // iOS (keyboard is an overlay) needs a manual lift there.
    //
    // The bottomNavigationBar slot is different: Flutter pins it to the very
    // bottom on BOTH platforms, so the keyboard covers it. When the toolbar
    // lives there, lift it by the keyboard inset on both platforms.
    final keyboardInset = widget.inBottomNavigationBar
        ? MediaQuery.of(context).viewInsets.bottom
        : (Platform.isIOS ? MediaQuery.of(context).viewInsets.bottom : 0.0);

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 14.h),
        decoration: BoxDecoration(
          color: AppColors.textWhiteColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if ((widget.showSkip ?? widget.focusNodes.length > 1) &&
              !_isLastField)
            GestureDetector(
              onTap: _onSkip,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
                child: Text(
                  widget.skipLabel,
                  style: AppTextStyleSU.semiBold16(AppColors.blueSegment),
                ),
              ),
            )
          else
            const SizedBox.shrink(),
          Builder(
            builder: (context) {
              // The Done/Next button is only disabled on the last field when
              // [doneEnabled] is false; intermediate "Next" steps stay active.
              final bool enabled = !_isLastField || widget.doneEnabled;
              return GestureDetector(
                onTap: enabled ? _onNext : null,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: enabled
                        ? AppColors.blueSegment
                        : AppColors.disableButtonColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    _isLastField ? widget.doneLabel : widget.nextLabel,
                    style: AppTextStyleSU.semiBold16(
                      enabled ? Colors.white : AppColors.disableButtonTextColor,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
        ),
      ),
    );
  }
}
