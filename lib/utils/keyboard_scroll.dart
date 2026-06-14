import 'package:flutter/material.dart';

/// Scrolls the field that owns [focusNode] up so the on-screen keyboard (and the
/// floating KeyboardToolbar) can't cover it.
///
/// Needed on pages that use `resizeToAvoidBottomInset: false`: there the scroll
/// viewport is NOT shrunk by the keyboard, so Flutter's built-in "scroll the
/// focused field into view" never triggers — the framework thinks the field is
/// already visible even though the keyboard is physically over it.
///
/// We align the focused field into the upper part of the viewport with an
/// explicit alignment. Because that fraction is always above the keyboard, this
/// works reliably no matter how tall the keyboard is or whether the inset has
/// been reported yet. [scrollController] is unused (the field's nearest
/// [Scrollable] is resolved from its context) but kept for call-site symmetry.
///
/// Call AFTER the keyboard has started animating in (e.g. from a focus listener
/// with a short delay) so the field's render box is laid out.
void scrollFocusedAboveKeyboard(
  FocusNode focusNode,
  ScrollController scrollController, {
  // Fraction of the viewport (from the top) to place the focused field at. ~15%
  // keeps it comfortably above any keyboard while staying near the top.
  double alignment = 0.15,
}) {
  final ctx = focusNode.context;
  if (ctx == null) return;

  Scrollable.ensureVisible(
    ctx,
    alignment: alignment,
    alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );
}
