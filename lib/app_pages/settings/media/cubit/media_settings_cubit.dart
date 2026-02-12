import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/settings_service.dart';
import 'package:rypm_app/app_pages/settings/media/cubit/media_settings_state.dart';

import 'package:rypm_app/models/settings/media_settings.dart';

class MediaSettingsCubit extends Cubit<MediaSettingsState> {
  MediaSettingsCubit() : super(MediaSettingsState());

  /// Fetch media settings from API
  Future<void> fetchSettings() async {
    try {
      emit(state.copyWith(isLoading: true, errorMessage: null));

      final response = await SettingsService.getMediaSettings();

      if (response != null && response.success == true) {
        emit(
          state.copyWith(
            settings: response.data,
            isLoading: false,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Failed to fetch media settings',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Error fetching media settings: $e',
        ),
      );
    }
  }

  /// Update media settings (PATCH with partial data)
  Future<void> updateSettings(Map<String, dynamic> partialData) async {
    final previousSettings = state.settings;
    final previousJson = previousSettings?.toJson();

    try {
      // Optimistic update: merge partialData into local state
      final updated = _mergeSettings(previousSettings, partialData);
      if (updated != null) {
        emit(state.copyWith(settings: updated, errorMessage: null));
      }

      final response = await SettingsService.updateMediaSettings(partialData);

      if (response != null && response.success == true) {
        emit(
          state.copyWith(
            settings: response.data,
            isLoading: false,
            errorMessage: null,
          ),
        );
      } else {
        _revertAndEmitError(previousJson, 'Failed to update media settings');
      }
    } catch (e) {
      _revertAndEmitError(
        previousJson,
        'Error updating media settings: $e',
      );
    }
  }

  void _revertAndEmitError(Map<String, dynamic>? previousJson, String msg) {
    if (previousJson != null) {
      emit(
        state.copyWith(
          settings: MediaSettingsData.fromJson(previousJson),
          isLoading: false,
          errorMessage: msg,
        ),
      );
    } else {
      emit(state.copyWith(isLoading: false, errorMessage: msg));
    }
  }

  MediaSettingsData? _mergeSettings(
    MediaSettingsData? current,
    Map<String, dynamic> partial,
  ) {
    if (current == null) return null;
    MediaSettingsData out = current;
    AutoDownloadOptions? mobile = current.autoDownloadMobileData;
    AutoDownloadOptions? wifi = current.autoDownloadWifi;

    if (partial.containsKey('upload_quality')) {
      out = out.copyWith(uploadQuality: partial['upload_quality'] as String?);
    }
    if (partial.containsKey('download_quality')) {
      out = out.copyWith(
        downloadQuality: partial['download_quality'] as String?,
      );
    }
    if (partial.containsKey('auto_download')) {
      out = out.copyWith(autoDownload: partial['auto_download'] as bool?);
    }
    if (partial['auto_download_mobile_data'] is Map) {
      final m = partial['auto_download_mobile_data'] as Map<String, dynamic>;
      mobile = _mergeAutoDownloadOptions(mobile, m);
      out = out.copyWith(autoDownloadMobileData: mobile);
    }
    if (partial['auto_download_wifi'] is Map) {
      final w = partial['auto_download_wifi'] as Map<String, dynamic>;
      wifi = _mergeAutoDownloadOptions(wifi, w);
      out = out.copyWith(autoDownloadWifi: wifi);
    }
    return out;
  }

  AutoDownloadOptions _mergeAutoDownloadOptions(
    AutoDownloadOptions? current,
    Map<String, dynamic> partial,
  ) {
    final c = current ?? AutoDownloadOptions();
    return AutoDownloadOptions(
      photos: partial['photos'] as bool? ?? c.photos,
      audio: partial['audio'] as bool? ?? c.audio,
      videos: partial['videos'] as bool? ?? c.videos,
      documents: partial['documents'] as bool? ?? c.documents,
    );
  }

  /// Update upload quality ('standard' | 'hd')
  Future<void> updateUploadQuality(String quality) async {
    await updateSettings({'upload_quality': quality});
  }

  /// Update download quality ('standard' | 'hd')
  Future<void> updateDownloadQuality(String quality) async {
    await updateSettings({'download_quality': quality});
  }

  /// Toggle auto-download on/off
  Future<void> toggleAutoDownload(bool value) async {
    await updateSettings({'auto_download': value});
  }

  /// Update auto-download over WiFi (deep merge)
  Future<void> updateAutoDownloadWifi(Map<String, bool> options) async {
    final payload = <String, bool>{};
    if (options.containsKey('photos')) payload['photos'] = options['photos']!;
    if (options.containsKey('audio')) payload['audio'] = options['audio']!;
    if (options.containsKey('videos')) payload['videos'] = options['videos']!;
    if (options.containsKey('documents')) {
      payload['documents'] = options['documents']!;
    }
    if (payload.isEmpty) return;
    await updateSettings({'auto_download_wifi': payload});
  }

  /// Update auto-download over mobile data (deep merge)
  Future<void> updateAutoDownloadMobileData(Map<String, bool> options) async {
    final payload = <String, bool>{};
    if (options.containsKey('photos')) payload['photos'] = options['photos']!;
    if (options.containsKey('audio')) payload['audio'] = options['audio']!;
    if (options.containsKey('videos')) payload['videos'] = options['videos']!;
    if (options.containsKey('documents')) {
      payload['documents'] = options['documents']!;
    }
    if (payload.isEmpty) return;
    await updateSettings({'auto_download_mobile_data': payload});
  }
}
