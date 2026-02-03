part of '../add_property_state.dart';

class PhotoAndVideoState {
  final PropertyAssessmentType? selectedPropertyAssessmentType;
  final List<String> photoUrls;
  final String? videoUrl;
  final String? networkVideoUrl;

  PhotoAndVideoState({
    this.selectedPropertyAssessmentType,
    this.photoUrls = const [],
    this.videoUrl,
    this.networkVideoUrl,
  });

  PhotoAndVideoState copyWith({
    NullableValue<PropertyAssessmentType>? selectedPropertyAssessmentType,
    List<String>? photoUrls,
    NullableValue<String>? videoUrl,
    NullableValue<String>? networkVideoUrl,
  }) {
    return PhotoAndVideoState(
      selectedPropertyAssessmentType:
          selectedPropertyAssessmentType != null
              ? selectedPropertyAssessmentType.value
              : this.selectedPropertyAssessmentType,
      photoUrls: photoUrls ?? this.photoUrls,
      videoUrl: videoUrl != null ? videoUrl.value : this.videoUrl,
      networkVideoUrl:
          networkVideoUrl != null
              ? networkVideoUrl.value
              : this.networkVideoUrl,
    );
  }
}
