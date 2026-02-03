import 'dart:io';

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class IdentityState {
  final bool showTips;
  final bool isUploadFrontSide;
  final File? frontSideImage;
  final File? backSideImage;
  final File? userFaceVerificationImage;
  final Face? detectedFace;
  final double detectionProgress;
  final bool isDetecting;
  final String selectedCountry;
  final String selectedCountryFlag;
  final int selectedIdCardIndex;

  const IdentityState({
    required this.showTips,
    this.isUploadFrontSide = true,
    required this.frontSideImage,
    required this.backSideImage,
    this.userFaceVerificationImage,
    this.detectedFace,
    this.detectionProgress = 0.0,
    this.isDetecting = false,
    this.selectedCountry = '',
    this.selectedCountryFlag = '',
    // this.selectedCountryFlag = '🇨🇦',
    this.selectedIdCardIndex = -1,
  });

  static const _unset = Object();

  factory IdentityState.initial() {
    return IdentityState(
      showTips: true,
      isUploadFrontSide: true,
      frontSideImage: null,
      backSideImage: null,
      userFaceVerificationImage: null,
      detectedFace: null,
      detectionProgress: 0.0,
      isDetecting: false,
      selectedCountry: '',
      selectedCountryFlag: '',
      selectedIdCardIndex: -1
    );
  }

  IdentityState copyWith({
    bool? showTips,
    bool? isUploadFrontSide,
    Object? frontSideImage = _unset,
    Object? backSideImage = _unset,
    Object? userFaceVerificationImage = _unset,
    Face? detectedFace,
    double? detectionProgress,
    bool? isDetecting,
    String? selectedCountry,
    String? selectedCountryFlag,
    int? selectedIdCardIndex,
  }) {
    return IdentityState(
      showTips: showTips ?? this.showTips,
      isUploadFrontSide: isUploadFrontSide ?? this.isUploadFrontSide,
      frontSideImage: identical(frontSideImage, _unset)
          ? this.frontSideImage
          : frontSideImage as File?,
      backSideImage: identical(backSideImage, _unset)
          ? this.backSideImage
          : backSideImage as File?,
      userFaceVerificationImage: identical(userFaceVerificationImage, _unset)
          ? this.userFaceVerificationImage
          : userFaceVerificationImage as File?,
      detectedFace: detectedFace ?? this.detectedFace,
      detectionProgress: detectionProgress ?? this.detectionProgress,
      isDetecting: isDetecting ?? this.isDetecting,
      selectedCountry: selectedCountry ?? this.selectedCountry,
      selectedCountryFlag: selectedCountryFlag ?? this.selectedCountryFlag,
      selectedIdCardIndex: selectedIdCardIndex ?? this.selectedIdCardIndex,
    );
  }
}

