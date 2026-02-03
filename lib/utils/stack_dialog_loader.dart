import 'package:flutter/material.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/utils/navigation.dart';

class StackDialogLoader {
  static void show() {
    // TODO: implement show
    showDialog(
      context: NavigationService.context,
      builder:
          (context) => AppLoader(),
    );
  }

  static void hide() {
    // TODO: implement hide
    if (NavigationService.context != null) {
      Navigator.pop(NavigationService.context);
    }
  }
}