import 'package:flutter/material.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/utils/navigation.dart';

class AppDialogLoader {
  static void show({
    Widget? child,
    bool barrierDismissible = false,
  }) {
    showDialog(context: NavigationService.context, builder: (context) => child ?? AppLoader(),);
    // Get.dialog(
    //   Dialog(
    //     backgroundColor: Colors.transparent,
    //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
    //     child: child ?? AppLoader(),
    //   ),
    //   barrierDismissible: barrierDismissible,
    // );
  }

  static Future<void> hide() async {
    // Get.closeAllSnackbars();
    // if (Get.isDialogOpen ?? false) {
    //   Get.close(1);
    // }
    NavigationService.goBack;
  }
}
