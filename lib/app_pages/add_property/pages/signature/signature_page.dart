import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:syncfusion_flutter_signaturepad/signaturepad.dart';

class SignatureScreen extends StatefulWidget {
  final String submitText;

  /// Called with the captured signature (base64 PNG data URI) and the resolved
  /// [signatureType] — either `"SIGNATURE"` or `"INITIALS"`.
  final void Function(String signature, String signatureType) onSubmit;
  final bool showSteps;

  const SignatureScreen({
    required this.submitText,
    required this.onSubmit,
    this.showSteps = true,
    super.key,
  });

  @override
  State<SignatureScreen> createState() => _SignatureScreenState();
}

class _SignatureScreenState extends State<SignatureScreen> {
  final GlobalKey<SfSignaturePadState> _signatureKey = GlobalKey();
  final GlobalKey<SfSignaturePadState> _initialsKey = GlobalKey();
  final GlobalKey<SfSignaturePadState> _signatureOptionKey = GlobalKey();
  final ValueNotifier _showSignatureHand = ValueNotifier(true);
  final GlobalKey _autoInitialKey = GlobalKey();
  final GlobalKey _autoSignatureKey = GlobalKey();
  final ValueNotifier _showInitialAutoSign = ValueNotifier(true);
  final ValueNotifier _showSignAutoSign = ValueNotifier(true);
  final ValueNotifier<bool> _bottomPadActive = ValueNotifier<bool>(false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).signatureTitle,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  32.verticalSpace,

                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context).signatureChooseHowToSignPrefix,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryColor,
                            textHeight: 24 / 20,
                          ),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).signatureSignWord,
                          style: AppTextStyleSU.semiBold24(
                            const Color(0xFF005CE6),
                            textHeight: 24 / 20,
                          ),
                        ),
                      ],
                    ),
                  ),

                  24.verticalSpace,

                  // Initials & Signature card
                  _buildSignatureOptionsCard(),

                  24.verticalSpace,

                  // "Or draw your signature below"
                  Center(
                    child: Text(
                      AppLocalizations.of(context).signatureOrDrawBelow,
                      style: AppTextStyleSU.semiBold18(
                        AppColors.primaryColor,
                        textHeight: 20 / 18,
                      ),
                    ),
                  ),

                  24.verticalSpace,

                  // Signature Pad
                  Expanded(
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _bottomPadActive,
                      builder:
                          (context, active, _) => Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color:
                                    active
                                        ? AppColors.newPrimaryColor
                                        : const Color(0xFFF3F4F6),
                                width: active ? 2 : 1.5,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14.5.r),
                              child: Listener(
                                behavior: HitTestBehavior.translucent,
                                onPointerDown: (_) {
                                  _showSignatureHand.value = false;
                                  _bottomPadActive.value = true;
                                },
                                child: Stack(
                                children: [
                                  // Signature pad
                                  SfSignaturePad(
                                    onDraw: (_, __) {
                                      _showSignatureHand.value = false;
                                      _bottomPadActive.value = true;
                                    },
                                    key: _signatureKey,
                                    backgroundColor: Colors.white,
                                    strokeColor: AppColors.primaryColor,
                                    minimumStrokeWidth: 2,
                                    maximumStrokeWidth: 4,
                                  ),
                                  // Placeholder illustration
                                  ValueListenableBuilder(
                                    valueListenable: _showSignatureHand,
                                    builder: (context, value, child) {
                                      if (!_showSignatureHand.value) {
                                        return SizedBox.shrink();
                                      }
                                      return IgnorePointer(
                                        child: Center(
                                          child: Image.asset(
                                            ImagePath.signatureSignImage,
                                            height: 200.h,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              ),
                            ),
                          ),
                    ),
                  ),

                  16.verticalSpace,

                  // Confirmation text
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context).signatureConfirmPrefix,
                          style: AppTextStyleSU.semiBold14(
                            AppColors.primaryColor,
                            textHeight: 18 / 14,
                          ),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).signatureLegallyValid,
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryColor,
                            textHeight: 18 / 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  12.verticalSpace,
                ],
              ),
            ),
          ),

          // Bottom section
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildSignatureOptionsCard() {
    final state = context.read<AuthCubit>().state;
    debugPrint(
      "=== SignatureScreen - AuthCubit state: ${state.userData?.toJson()} ===",
    );
    return ValueListenableBuilder<bool>(
      valueListenable: _bottomPadActive,
      builder:
          (context, bottomActive, _) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _bottomPadActive.value = false,
            child: Container(
            width: double.infinity,
            height: 124.h,
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color:
                    bottomActive
                        ? const Color(0xFFF3F4F6)
                        : AppColors.newPrimaryColor,
                width: bottomActive ? 1.5 : 2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Initials side
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 70.h,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: Stack(
                            children: [
                              IgnorePointer(
                                child: SfSignaturePad(
                                  key: _initialsKey,
                                  backgroundColor: const Color(0xFFF9FAFB),
                                  strokeColor: AppColors.primaryColor,
                                  minimumStrokeWidth: 1.5,
                                  maximumStrokeWidth: 3,
                                ),
                              ),
                              ValueListenableBuilder(
                                valueListenable: _showInitialAutoSign,
                                builder: (context, value, child) {
                                  if (!_showInitialAutoSign.value) {
                                    return SizedBox.shrink();
                                  }
                                  return _buildAutoSignSection(
                                    state.userData?.firstName?[0] ?? "NA",
                                    _autoInitialKey,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      4.verticalSpace,
                      Text(
                        AppLocalizations.of(context).signatureInitials,
                        style: AppTextStyleSU.regular18(
                          const Color(0xFF6A7282),
                          textHeight: 20 / 18,
                        ),
                      ),
                    ],
                  ),
                ),
                // Signature side
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 70.h,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: Stack(
                            children: [
                              IgnorePointer(
                                child: SfSignaturePad(
                                  key: _signatureOptionKey,
                                  backgroundColor: const Color(0xFFF9FAFB),
                                  strokeColor: AppColors.primaryColor,
                                  minimumStrokeWidth: 1.5,
                                  maximumStrokeWidth: 3,
                                ),
                              ),
                              ValueListenableBuilder(
                                valueListenable: _showSignAutoSign,
                                builder: (context, value, child) {
                                  if (!_showSignAutoSign.value) {
                                    return SizedBox.shrink();
                                  }
                                  return _buildAutoSignSection(
                                    "${state.userData?.firstName}${state.userData?.lastName}",
                                    _autoSignatureKey,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      4.verticalSpace,
                      Text(
                        AppLocalizations.of(context).signatureLabel,
                        style: AppTextStyleSU.regular18(
                          const Color(0xFF6A7282),
                          textHeight: 20 / 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ),
    );
  }

  Widget _buildAutoSignSection(String text, GlobalKey key) {
    return Row(
      children: [
        RepaintBoundary(
          key: key,
          child: Container(
            width: getScreenWidth() / 2 - 32.w,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            alignment: Alignment.center,
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'DancingScript',
                fontSize: 16.sp,
                color: AppColors.primaryColor,
                height: 1.1,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<ui.Image?> _captureBoundary(GlobalKey key) async {
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    return boundary.toImage(pixelRatio: 3.0);
  }

  Widget _buildBottomSection() {
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          12.verticalSpace,
          // Next Button
          AppCommonButtonContainer(
            text: widget.submitText,
            height: 50.h,
            onPressed: () async {
              ui.Image? image;
              // Resolved alongside the image so the API knows whether the user
              // provided a full signature or just initials.
              String signatureType = "SIGNATURE";

              // 1. Bottom drawing pad (primary)
              final bottomPaths = _signatureKey.currentState?.toPathList();
              if (bottomPaths != null && bottomPaths.isNotEmpty) {
                image = await _signatureKey.currentState?.toImage(
                  pixelRatio: 3.0,
                );
                signatureType = "SIGNATURE";
              }

              // 2. Signature option in top card
              if (image == null) {
                final sigPaths = _signatureOptionKey.currentState?.toPathList();
                if (sigPaths != null && sigPaths.isNotEmpty) {
                  image = await _signatureOptionKey.currentState?.toImage(
                    pixelRatio: 3.0,
                  );
                  signatureType = "SIGNATURE";
                }
              }

              // 3. Initials option in top card
              if (image == null) {
                final initPaths = _initialsKey.currentState?.toPathList();
                if (initPaths != null && initPaths.isNotEmpty) {
                  image = await _initialsKey.currentState?.toImage(
                    pixelRatio: 3.0,
                  );
                  signatureType = "INITIALS";
                }
              }

              // 4. Auto-generated cursive (signature card)
              if (image == null) {
                image = await _captureBoundary(_autoSignatureKey);
                if (image != null) signatureType = "SIGNATURE";
              }

              // 5. Auto-generated cursive (initials card)
              if (image == null) {
                image = await _captureBoundary(_autoInitialKey);
                if (image != null) signatureType = "INITIALS";
              }

              if (image == null) {
                ShowAppMessage.showToast(
                  AppLocalizations.of(context).signatureDrawBeforeProceeding,
                  type: ToastType.error,
                );
                return;
              }

              // Composite the signature onto a white background
              final recorder = ui.PictureRecorder();
              final canvas = Canvas(recorder);
              final paint = Paint()..color = Colors.white;
              canvas.drawRect(
                Rect.fromLTWH(
                  0,
                  0,
                  image.width.toDouble(),
                  image.height.toDouble(),
                ),
                paint,
              );
              canvas.drawImage(image, Offset.zero, Paint());
              final picture = recorder.endRecording();
              final composited = await picture.toImage(
                image.width,
                image.height,
              );

              final byteData = await composited.toByteData(
                format: ui.ImageByteFormat.png,
              );
              if (byteData == null) return;

              final bytes = byteData.buffer.asUint8List();
              final base64String =
                  "data:image/png;base64,${base64Encode(bytes)}";

              Navigator.of(context).pop();
              widget.onSubmit(base64String, signatureType);
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: AppColors.newPrimaryColor,
            textColor: Colors.white,
          ),

          // if (widget.showSteps) _buildProgressBar(),
          // if (widget.showSteps) 16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // 5 segments, first 4 active
    return Row(
      children: List.generate(5, (index) {
        final isActive = index <= 3;
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 4 ? 5.w : 0),
            decoration: BoxDecoration(
              color:
                  isActive ? AppColors.primaryColor : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
