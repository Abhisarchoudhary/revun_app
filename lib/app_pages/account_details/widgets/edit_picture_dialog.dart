import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

/// Result returned by [EditPictureDialog].
/// - [file] is set when the user saved the cropped picture.
/// - [replace] is true when the user tapped the swap icon to re-pick.
class EditPictureResult {
  final File? file;
  final bool replace;

  const EditPictureResult({this.file, this.replace = false});
}

/// "Edit picture" crop dialog — the image fills a square (cover), the user pans
/// by dragging and zooms with the "Adjust size" slider, with a rule-of-thirds
/// grid and a circular mask previewing the round profile picture.
class EditPictureDialog extends StatefulWidget {
  /// Local file to crop (new pick). Either this or [imageUrl] must be set.
  final String? imagePath;

  /// Existing network photo to preview (edit flow, before a new pick).
  final String? imageUrl;

  /// When false the Save button is disabled. Defaults to true so both the add
  /// flow and the edit flow (adjusting the existing photo) can save directly.
  final bool canSave;

  /// When true, Save stays disabled until the user actually adjusts the image
  /// (pan or zoom) — used in the edit flow so re-saving the unchanged existing
  /// photo is blocked.
  final bool requireAdjustment;

  const EditPictureDialog({
    super.key,
    this.imagePath,
    this.imageUrl,
    this.canSave = true,
    this.requireAdjustment = false,
  }) : assert(imagePath != null || imageUrl != null);

  @override
  State<EditPictureDialog> createState() => _EditPictureDialogState();
}

class _EditPictureDialogState extends State<EditPictureDialog> {
  final GlobalKey _boundaryKey = GlobalKey();

  // Slider drives the zoom of the image inside the square.
  static const double _minScale = 1.0;
  static const double _maxScale = 4.0;
  double _scale = 1.0;
  double _baseScale = 1.0;
  Offset _offset = Offset.zero;

  bool _isProcessing = false;

  // True once the user has panned or zoomed the image. Drives Save enablement
  // when [widget.requireAdjustment] is set (the edit flow).
  bool _adjusted = false;

  void _onScaleStart(ScaleStartDetails d) {
    _baseScale = _scale;
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    setState(() {
      _scale = (_baseScale * d.scale).clamp(_minScale, _maxScale);
      _offset += d.focalPointDelta;
      _adjusted = true;
    });
  }

  void _onSliderChanged(double value) {
    setState(() {
      _scale = value;
      _adjusted = true;
    });
  }

  /// Renders the source image — a local file (new pick) or a network URL
  /// (existing photo preview).
  Widget _sourceImage(BoxFit fit, double box) {
    if (widget.imagePath != null) {
      return Image.file(
        File(widget.imagePath!),
        width: box,
        height: box,
        fit: fit,
      );
    }
    // Uses the same cache as the avatar so it loads instantly.
    return CachedNetworkImage(
      imageUrl: widget.imageUrl!,
      width: box,
      height: box,
      fit: fit,
    );
  }

  Future<void> _save() async {
    setState(() => _isProcessing = true);
    try {
      final boundary =
          _boundaryKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/profile_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      if (byteData != null) {
        await file.writeAsBytes(byteData.buffer.asUint8List());
      }
      if (mounted) {
        Navigator.of(context).pop(EditPictureResult(file: file));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to process image')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final double box = 297.w;
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + swap icon
            Row(
              children: [
                Text(
                  l10n.editPictureTitle,
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
                const Spacer(),
                InkWell(
                  onTap:
                      _isProcessing
                          ? null
                          : () => Navigator.of(
                            context,
                          ).pop(const EditPictureResult(replace: true)),
                  child: SvgIcon(
                    assetPath: ImagePath.replaceIcon2,
                    height: 20.h,
                    width: 20.w,
                  ),
                ),
              ],
            ),
            20.verticalSpace,

            // Crop area: image fills the square (cover) + circle/grid overlay.
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: SizedBox(
                width: box,
                height: box,
                child: Stack(
                  children: [
                    // Pan + zoom image, captured on save.
                    Positioned.fill(
                      child: GestureDetector(
                        onScaleStart: _isProcessing ? null : _onScaleStart,
                        onScaleUpdate: _isProcessing ? null : _onScaleUpdate,
                        child: RepaintBoundary(
                          key: _boundaryKey,
                          child: ClipRect(
                            child: Transform(
                              alignment: Alignment.center,
                              transform:
                                  Matrix4.identity()
                                    ..translateByDouble(
                                      _offset.dx,
                                      _offset.dy,
                                      0,
                                      1,
                                    )
                                    ..scaleByDouble(_scale, _scale, 1, 1),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  // Blurred "cover" fill so the corners are
                                  // never empty for non-square photos.
                                  ImageFiltered(
                                    imageFilter: ui.ImageFilter.blur(
                                      sigmaX: 16,
                                      sigmaY: 16,
                                    ),
                                    child: _sourceImage(BoxFit.cover, box),
                                  ),
                                  // Whole image, fully visible (not zoomed).
                                  _sourceImage(BoxFit.contain, box),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Circle mask + rule-of-thirds grid (visual only).
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(painter: _CircleGridPainter()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            20.verticalSpace,

            // Adjust size slider
            Text(
              l10n.editPictureAdjustSize,
              style: AppTextStyleSU.regular16(AppColors.primaryColor),
            ),
            5.verticalSpace,
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2.h,
                activeTrackColor: AppColors.primaryColor,
                inactiveTrackColor: AppColors.lightGrayBorderColor,
                thumbColor: AppColors.primaryColor,
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              ),
              child: Slider(
                value: _scale,
                min: _minScale,
                max: _maxScale,
                onChanged: _isProcessing ? null : _onSliderChanged,
              ),
            ),
            12.verticalSpace,

            // Cancel / Save
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed:
                        _isProcessing
                            ? null
                            : () => Navigator.of(context).pop(),
                    child: Text(
                      l10n.cancel,
                      style: AppTextStyleSU.regular18(AppColors.subTextColor),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed:
                        (_isProcessing ||
                                !widget.canSave ||
                                (widget.requireAdjustment && !_adjusted))
                            ? null
                            : _save,
                    child:
                        _isProcessing
                            ? SizedBox(
                              height: 20.h,
                              width: 20.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primaryColor,
                              ),
                            )
                            : Text(
                              l10n.save,
                              style: AppTextStyleSU.semiBold18(
                                AppColors.newPrimaryColor,
                              ),
                            ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Darkens the corners outside the largest centered circle and draws a thin
/// white circle outline plus a rule-of-thirds grid over the crop square.
class _CircleGridPainter extends CustomPainter {
  const _CircleGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    // Darken outside the circle.
    final mask =
        Path()
          ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
          ..addOval(Rect.fromCircle(center: center, radius: radius))
          ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      mask,
      Paint()..color = Colors.black.withValues(alpha: 0.45),
    );

    final line =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white;

    // Rule-of-thirds grid.
    for (int i = 1; i < 3; i++) {
      final dx = size.width * i / 3;
      final dy = size.height * i / 3;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), line);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), line);
    }

    // Circle outline.
    canvas.drawCircle(center, radius, line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
