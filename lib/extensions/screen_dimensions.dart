import 'package:flutter/material.dart';

double getScreenWidth() {
  final window = WidgetsBinding.instance.window;
  final screenWidth = window.physicalSize.width / window.devicePixelRatio;
  return screenWidth;
}

double getScreenHeight() {
  final window = WidgetsBinding.instance.window;
  final screenHeight = window.physicalSize.height / window.devicePixelRatio;
  return screenHeight;
}

double getCurvedScreenBottomPadding() {
  final window = WidgetsBinding.instance.window;
  final bottomPadding = window.viewInsets.bottom;
  return bottomPadding;
}

bool isFoldInPhone() {
  final window = WidgetsBinding.instance.window;
  final screenWidth = window.physicalSize.width / window.devicePixelRatio;
  return screenWidth <= 360;
}
