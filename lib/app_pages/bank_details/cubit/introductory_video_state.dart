import 'dart:io';

class IntroductoryVideoState {
  final File? introVideoFile;
  final String? apiVideoUrl;
  final bool isFormValid;
  final bool isLoading;
  final bool isLoadingVideo;
  final bool hasError;
  final String? errorMessage;

  IntroductoryVideoState({
    this.introVideoFile,
    this.apiVideoUrl,
    this.isFormValid = false,
    this.isLoading = false,
    this.isLoadingVideo = false,
    this.hasError = false,
    this.errorMessage,
  });

  // Helper getters
  bool get hasVideo => introVideoFile != null || apiVideoUrl != null;
  bool get hasLocalVideo => introVideoFile != null;
  bool get hasApiVideo => apiVideoUrl != null && introVideoFile == null;

  factory IntroductoryVideoState.initial() {
    return IntroductoryVideoState(
      isFormValid: false,
      isLoading: false,
      isLoadingVideo: false,
      hasError: false,
    );
  }

  IntroductoryVideoState copyWith({
    File? introVideoFile,
    bool clearLocalVideo = false,
    String? apiVideoUrl,
    bool? isFormValid,
    bool? isLoading,
    bool? isLoadingVideo,
    bool? hasError,
    String? errorMessage,
    bool clearApiVideo = false,
  }) {
    final allowsLocalVideoReset = clearLocalVideo;
    return IntroductoryVideoState(
      introVideoFile:
          allowsLocalVideoReset
              ? null
              : (introVideoFile ?? this.introVideoFile),
      apiVideoUrl: clearApiVideo ? null : (apiVideoUrl ?? this.apiVideoUrl),
      isFormValid: isFormValid ?? this.isFormValid,
      isLoading: isLoading ?? this.isLoading,
      isLoadingVideo: isLoadingVideo ?? this.isLoadingVideo,
      hasError: hasError ?? this.hasError,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
