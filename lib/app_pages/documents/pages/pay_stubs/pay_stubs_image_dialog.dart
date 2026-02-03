import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/utils/image_path.dart';

class PayStubsImageDialog extends StatelessWidget {
  final String imagePath;

  const PayStubsImageDialog({super.key, required this.imagePath});

  static void show(BuildContext context, {String? imagePath}) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.9),
      builder: (context) {
        return PayStubsImageDialog(
          imagePath: imagePath ?? ImagePath.immigrationDummyImg9,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        children: [
          Center(child: Image.asset(imagePath, fit: BoxFit.contain)),
          Positioned(
            top: 40.h,
            right: 16.w,
            child: IconButton(
              icon: Icon(Icons.close, color: Colors.white, size: 30.sp),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}
