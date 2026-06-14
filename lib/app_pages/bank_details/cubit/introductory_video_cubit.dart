import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import '../../../../api/api_service/account_details.dart';
import '../../../../api/base_service.dart';
import 'introductory_video_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:video_compress/video_compress.dart';

class IntroductoryVideoCubit extends Cubit<IntroductoryVideoState> {
  final BaseService _apiService = BaseService();

  IntroductoryVideoCubit() : super(IntroductoryVideoState.initial());

  void init() {
    emit(IntroductoryVideoState.initial());
    checkData();
  }

  Future<void> checkData() async {
    try {
      emit(state.copyWith(isLoadingVideo: true));
      // First, fetch the account information to check if introductory_video exists
      final response = await _apiService.get('/account-information');

      if (response != null && response['success'] == true) {
        final data = response['data'];

        // Check if introductory_video field exists and is not empty
        if (data != null && data['introductory_video'] != null) {
          final introVideo = data['introductory_video'];

          // Check if it's an array/list and not empty, or if it's an object with data
          bool hasVideo = false;

          if (introVideo is List) {
            hasVideo = introVideo.isNotEmpty;
          } else if (introVideo is Map) {
            // If it's a map/object, check if it has a URL or any content
            hasVideo =
                introVideo.containsKey('url') ||
                introVideo.containsKey('videoUrl') ||
                introVideo.containsKey('data');
          }

          if (hasVideo) {
            log('Introductory video data exists, loading it...');
            loadIntroductoryData();
          } else {
            emit(
              state.copyWith(
                isLoadingVideo: false,
                apiVideoUrl: null,
                hasError: false,
                isFormValid: false,
              ),
            );
          }
        } else {
          log('No introductory video field found or it is null');
          emit(
            state.copyWith(
              isLoadingVideo: false,
              apiVideoUrl: null,
              hasError: false,
              isFormValid: false,
            ),
          );
        }
      } else {
        // API request failed or returned success: false
        log('API request unsuccessful: $response');
        emit(
          state.copyWith(
            isLoadingVideo: false,
            hasError: false,
            errorMessage: null,
          ),
        );
      }
    } catch (e) {
      log('Error checking video data: $e');
      emit(
        state.copyWith(
          isLoadingVideo: false,
          hasError: false,
          errorMessage: null,
        ),
      );
    }
  }

  Future<void> loadIntroductoryData() async {
    try {
      emit(state.copyWith(isLoadingVideo: true));
      log('Loading latest video data from API...');

      final response = await _apiService.get(
        '/account-information?type=INTRODUCTORY_VIDEO',
      );

      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null && data is List && data.isNotEmpty) {
          final latestVideo = data.first;
          log('Latest video data found: $latestVideo');

          // Extract video URL from the response
          // Check multiple possible locations for the video URL
          String? videoUrl;

          // Try different possible paths for the video URL
          if (latestVideo['videoUrl'] != null) {
            videoUrl = latestVideo['videoUrl'];
          } else if (latestVideo['url'] != null) {
            videoUrl = latestVideo['url'];
          } else if (latestVideo['data'] != null &&
              latestVideo['data']['videoUrl'] != null) {
            videoUrl = latestVideo['data']['videoUrl'];
          } else if (latestVideo['data'] != null &&
              latestVideo['data']['url'] != null) {
            videoUrl = latestVideo['data']['url'];
          }

          if (videoUrl != null && videoUrl.isNotEmpty) {
            log('Video URL found: $videoUrl');
            emit(
              state.copyWith(
                apiVideoUrl: videoUrl,
                isFormValid: true,
                isLoadingVideo: false,
                hasError: false,
              ),
            );
          } else {
            log('No video URL found in the response data');
            // No video URL found, but this is not an error - just no video yet
            emit(
              state.copyWith(
                isLoadingVideo: false,
                apiVideoUrl: null,
                hasError: false,
                isFormValid: false,
              ),
            );
          }
        } else {
          log('No video data found in API response - empty or null data');
          // No video data, but not an error - user hasn't uploaded yet
          emit(
            state.copyWith(
              isLoadingVideo: false,
              apiVideoUrl: null,
              hasError: false,
              isFormValid: false,
            ),
          );
        }
      } else {
        // API request failed or returned success: false
        log('API request unsuccessful: $response');
        emit(
          state.copyWith(
            isLoadingVideo: false,
            hasError: false, // Don't show error for no video
            errorMessage: null,
          ),
        );
      }
    } catch (e) {
      log('Error loading video data: $e');
      // Only show error if it's a network/server error, not missing video
      emit(
        state.copyWith(
          isLoadingVideo: false,
          hasError: false, // Don't treat as error
          errorMessage: null,
        ),
      );
    }
  }

  // Update when user records/selects new video
  Future<void> updateIntroVideo(File file, BuildContext context) async {
    emit(
      state.copyWith(
        introVideoFile: file,
        isFormValid: true,
        clearApiVideo: true, // Clear API video when user selects new one
        hasError: false,
        errorMessage: null,
      ),
    );
    // Auto-upload the video
    await _saveIntroductoryVideo(context: context, file: file);
  }

  void clearIntroVideo() {
    emit(
      state.copyWith(
        clearLocalVideo: true,
        isFormValid: false,
        hasError: false,
        errorMessage: null,
        clearApiVideo: true,
      ),
    );
  }

  Future<File?> _compressVideo(File file) async {
    try {
      // Don't kick off a second compression while one is already running —
      // concurrent VideoCompress jobs can crash the native MediaCodec layer.
      if (VideoCompress.isCompressing) {
        log("Compression already in progress, uploading original file");
        return file;
      }
      final info = await VideoCompress.compressVideo(
        file.path,
        quality: VideoQuality.MediumQuality,
        deleteOrigin: false,
      );
      // Fall back to the original file if compression yields nothing.
      return info?.file ?? file;
    } catch (e) {
      log("Compression error: $e");
      return file;
    }
  }

  // ---------------- Save ---------------- //
  Future<void> _saveIntroductoryVideo({
    required BuildContext context,
    required File file,
  }) async {
    try {
      emit(state.copyWith(isLoading: true, hasError: false));
      final compressed = await _compressVideo(file);
      final uploadFile = compressed ?? file;

      log("Uploading Intro Video...");

      final response = await AccountDetailsService.uploadIntroductoryVideo(
        uploadFile,
      );

      // _handleError returns the error body (e.g. {statusCode: 500, ...}) which
      // is non-null, so a plain null check treats failures as success. Require an
      // actual success flag / 2xx status instead.
      final statusCode = response?['statusCode'];
      final isSuccess =
          response != null &&
          (response['success'] == true ||
              (statusCode is int && statusCode >= 200 && statusCode < 300));

      if (isSuccess) {
        context.read<AccountDetailsCubit>().fetchAccountInformation();
        log("✅ Introductory video uploaded successfully: $response");
        emit(state.copyWith(isLoading: false, hasError: false));
      } else {
        log("❌ Failed to upload introductory video: $response");
        emit(
          state.copyWith(
            isLoading: false,
            hasError: true,
            errorMessage:
                AppLocalizations.of(context).bankDetailsVideoUploadFailed,
          ),
        );
      }
    } catch (e) {
      log("Error uploading intro video: $e");
      emit(
        state.copyWith(
          isLoading: false,
          hasError: true,
          errorMessage:
              AppLocalizations.of(context).bankDetailsVideoUploadError,
        ),
      );
    }
  }

  // ---------------- Navigation ---------------- //
  void onNextButtonPressed(BuildContext context) {
    print("Next button pressed");
    if (state.introVideoFile != null) {
      _saveIntroductoryVideo(
        context: context,
        file: state.introVideoFile!,
      ).then((_) {
        if (!state.hasError) {
          Navigator.pop(context);
        }
      });
    }
  }
}
