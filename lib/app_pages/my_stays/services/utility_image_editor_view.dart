import 'dart:io';
import 'dart:ui' as ui;

import 'package:crop_image/crop_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:revun/app_pages/documents/pages/government/government_image_editor_view.dart'
    show ImageEditAction;
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/delete_dialog.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class UtilityImageEditorView extends StatefulWidget {
  const UtilityImageEditorView({
    super.key,
    required this.imagePath,
    required this.title,
    this.height,
    this.width,
  });

  final String imagePath;
  final String title;
  final int? height;
  final int? width;

  @override
  State<UtilityImageEditorView> createState() => _UtilityImageEditorViewState();
}

class _UtilityImageEditorViewState extends State<UtilityImageEditorView> {
  late CropController controller;
  ImageEditAction selectedAction = ImageEditAction.crop;
  late Image image;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    image = Image.file(File(widget.imagePath));
    controller = CropController(
      aspectRatio: null,
      defaultCrop: const Rect.fromLTRB(0.1, 0.1, 0.9, 0.9),
    );
  }

  Future<void> _onUpload() async {
    setState(() => _isLoading = true);
    try {
      final ui.Image cropped = await controller.croppedBitmap();
      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.png',
      );
      final byteData =
          await cropped.toByteData(format: ui.ImageByteFormat.png);
      if (byteData != null) {
        file.writeAsBytesSync(byteData.buffer.asUint8List());
      }
      if (!mounted) return;
      Navigator.pop(context, file.path);
    } catch (e) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(AppLocalizations.of(context).utilityImageEditorErrorTitle),
          content: Text(
            AppLocalizations.of(context).utilityImageEditorErrorMessage,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context).ok),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: widget.title),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          children: [
            20.verticalSpace,
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              child: AspectRatio(
                aspectRatio: widget.width != null && widget.height != null
                    ? widget.width! / widget.height!
                    : 4 / 3,
                child: Container(
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      width: 1.5.w,
                      color: AppColors.lightText,
                    ),
                  ),
                  child: CropImage(
                    controller: controller,
                    image: image,
                    alwaysMove: true,
                    touchSize: 100,
                  ),
                ),
              ),
            ),
            30.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ToolButton(
                  asset: ImagePath.cropImage,
                  selected: selectedAction == ImageEditAction.crop,
                  onTap: () =>
                      setState(() => selectedAction = ImageEditAction.crop),
                ),
                32.horizontalSpace,
                _ToolButton(
                  asset: ImagePath.rotateImage,
                  selected: selectedAction == ImageEditAction.rotate,
                  onTap: () => setState(() {
                    selectedAction = ImageEditAction.rotate;
                    controller.aspectRatio = null;
                    controller.rotateLeft();
                  }),
                ),
                32.horizontalSpace,
                _ToolButton(
                  asset: ImagePath.deleteIcon2,
                  selected: selectedAction == ImageEditAction.delete,
                  onTap: () {
                    setState(() => selectedAction = ImageEditAction.delete);
                    showDialog(
                      context: context,
                      builder: (_) => DeleteDialog(
                        title: AppLocalizations.of(context).utilityImageEditorDeletePhotoTitle,
                        subtitle:
                            AppLocalizations.of(context).utilityImageEditorDeletePhotoSubtitle,
                        btn2Text: AppLocalizations.of(context).utilityImageEditorDelete,
                        btn1Text: AppLocalizations.of(context).cancel,
                        btn2Click: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                        },
                        btn1Click: () => Navigator.of(context).pop(),
                      ),
                    );
                  },
                ),
              ],
            ),
            16.verticalSpace,
            Text(
              AppLocalizations.of(context).utilityImageEditorAdjustCorners,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.regular14(
                AppColors.textgroundGrey,
                textHeight: 20 / 14,
              ),
            ),
            36.verticalSpace,
            AppCommonButtonContainer(
              text: '',
              fontStyle: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
              onPressed: _onUpload,
              borderRadius: BorderRadius.circular(16.r),
              child: _isLoading
                  ? const LoadingIndicator()
                  : Text(
                      AppLocalizations.of(context).utilityImageEditorUpload,
                      style: AppTextStyleSU.semiBold16(Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final String asset;
  final bool selected;
  final VoidCallback onTap;

  const _ToolButton({
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 28.h,
        width: 28.w,
        decoration: BoxDecoration(
          color: selected ? AppColors.disableButtonColor : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: SvgIcon(assetPath: asset),
      ),
    );
  }
}
