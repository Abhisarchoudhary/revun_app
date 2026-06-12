import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crop_image/crop_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/delete_dialog.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class CommonCropperPage extends StatefulWidget {
  final File originalFile;
  final bool isFront;
  final Function(File) onUploadPress;
  final String title;

  const CommonCropperPage({
    super.key,
    required this.originalFile,
    required this.isFront,
    required this.onUploadPress,
    this.title = "Front of ID",
  });

  @override
  State<CommonCropperPage> createState() => _CommonCropperPageState();
}

class _CommonCropperPageState extends State<CommonCropperPage> {
  final cropController = CropController();

  bool isCropImage = true;
  bool isProcessing = false;

  Future<void> _cropAndReturn() async {
    if (!isCropImage) {
      widget.onUploadPress(widget.originalFile);
      return;
    }
    setState(() => isProcessing = true);

    // 1. Get cropped ui.Image (NOT Flutter Image widget)
    ui.Image uiImage = await cropController.croppedBitmap();

    // 2. Convert to PNG bytes
    ByteData? byteData = await uiImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    Uint8List pngBytes = byteData!.buffer.asUint8List();

    // 3. Save file
    final dir = await getTemporaryDirectory();
    final file = File(
      "${dir.path}/crop_${DateTime.now().millisecondsSinceEpoch}.png",
    );
    await file.writeAsBytes(pngBytes);

    setState(() => isProcessing = false);
    widget.onUploadPress(file);
    // Navigator.pop(context, file);
  }

  @override
  void dispose() {
    cropController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        leading: BackButton(color: Colors.black),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),

      body: Column(
        children: [
          const SizedBox(height: 12),

          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
                color: Colors.grey.shade200,
              ),
              clipBehavior: Clip.hardEdge,
              child:
                  isCropImage
                      ? CropImage(
                        controller: cropController,
                        image: Image.file(widget.originalFile),
                        paddingSize: 10,
                        alwaysMove: true,
                        gridColor: Colors.white38,
                        gridCornerColor: Colors.white,
                      )
                      : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Image.file(widget.originalFile),
                      ),
            ),
          ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _iconButton(ImagePath.cropImage, () {
                setState(() {
                  isCropImage = !isCropImage;
                });
              }),
              const SizedBox(width: 30),
              _iconButton(ImagePath.rotateImage, () {
                setState(() {
                  isCropImage = true;
                });
                cropController.rotateRight();
              }),
              const SizedBox(width: 30),
              _iconButton(ImagePath.deleteIcon2, () {
                showDialog(
                  context: context,
                  builder:
                      (context) => DeleteDialog(
                        title: AppLocalizations.of(context).commonDeleteThisPhotoTitle,
                        subtitle: AppLocalizations.of(context).commonDeleteThisPhotoSubtitle,
                        btn1Text: AppLocalizations.of(context).commonCancel,
                        btn2Text: AppLocalizations.of(context).commonDelete,
                        btn1Click: () => Navigator.of(context).pop(),
                        btn2Click: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).pop(null);
                        },
                      ),
                );
              }),
            ],
          ),

          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              AppLocalizations.of(context).commonAdjustCornersInstruction,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular14(
                AppColors.textgroundGrey,
                textHeight: 1.25,
              ),
            ),
          ),

          const SizedBox(height: 20),

          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: AppCommonButton(
                text: AppLocalizations.of(context).commonUpload,
                onPressed: _cropAndReturn,
                isLoading: isProcessing,
                width: double.infinity,
                backgroundColor: AppColors.newPrimaryColor,
                borderColor: Colors.transparent,
              ),
            ),
            /*Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isProcessing ? null : _cropAndReturn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF002244),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: isProcessing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  "Upload",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            )*/
          ),
        ],
      ),
    );
  }

  Widget _iconButton(String icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(shape: BoxShape.circle),
        child: SvgIcon(
          assetPath: icon,
          color: AppColors.primaryColor,
          height: 28.h,
          width: 28.w,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
