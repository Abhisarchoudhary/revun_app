import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:rypm_app/app_pages/identity_verification/cubit/identity_state.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/packages/src/show_capture.dart';
import 'package:rypm_app/utils/navigation.dart';

class IdentityCubit extends Cubit<IdentityState> {
  IdentityCubit() : super(IdentityState.initial());

  Timer? _progressTimer;

  @override
  void onChange(Change<IdentityState> change) {
    // TODO: implement onChange
    super.onChange(change);
  }

  /// Reset the entire state to its initial state
  void resetState() {
    _progressTimer?.cancel();
    _progressTimer = null;
    emit(IdentityState.initial());
  }

  changeShowTipsStatus(bool status) {
    emit(state.copyWith(showTips: status));
  }

  changeUploadSide(bool? status) {
    // emit(state.copyWith(isUploadFrontSide: status));
  }

  uploadImage(File image,bool isFrontUpload) {
    if(state.frontSideImage == null) {
      emit(state.copyWith(frontSideImage: image));
    } else {
      emit(state.copyWith(backSideImage: image));
    }
  }

  removeFrontSideImage() => emit(state.copyWith(frontSideImage: null));
  removeBackSideImage() => emit(state.copyWith(backSideImage: null));
  updateUserFaceVerificationImage(File? image) => emit(state.copyWith(userFaceVerificationImage: image));

  updateCountrySelection(String country,String selectedCountryFlag) {
    emit(state.copyWith(selectedCountry: country,selectedCountryFlag: selectedCountryFlag));
  }

  updateCarSelectedIndex(int index) => emit(state.copyWith(selectedIdCardIndex: index));

  idVerification() async {
    if(state.isUploadFrontSide == null) {
      ShowAppMessage.showToast("Select document side first",type: ToastType.error);
      return;
    }
    File? idCapture = await showCapture(
      context: NavigationService.context,
      title: "Scan ID",
      isFrontSide: state.frontSideImage == null,
    );
    if(idCapture != null) {
      uploadImage(idCapture, state.frontSideImage == null);
    }
  }

  void updateFace(Face? face, Size previewSize) {
    final inside = _isFaceInsideCircle(face, previewSize);

    if (inside) {
      if (state.detectionProgress < 1.0 && _progressTimer == null) {
        _progressTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
          final next = state.detectionProgress + 0.01;
          if (next >= 1.0) {
            _progressTimer?.cancel();
            _progressTimer = null;
            emit(state.copyWith(detectionProgress: 1.0));
          } else {
            emit(state.copyWith(detectionProgress: next));
          }
        });
      }
    } else {
      _progressTimer?.cancel();
      _progressTimer = null;
      if (state.detectionProgress != 0.0) {
        emit(state.copyWith(detectionProgress: 0.0));
      }
    }

    emit(state.copyWith(detectedFace: face));
  }

  void setDetecting(bool isDetecting) {
    emit(state.copyWith(isDetecting: isDetecting));
  }

  bool _isFaceInsideCircle(Face? face, Size previewSize, {double radius = 40}) {
    if (face == null) return false;
    final faceCenter = Offset(
      previewSize.width - face.boundingBox.center.dx,
      face.boundingBox.center.dy,
    );
    final circleCenter = Offset(
      previewSize.width / 2,
      previewSize.height / 1.8,
    );

    final distance = (faceCenter - circleCenter).distance;
    return distance <= radius;
  }
}