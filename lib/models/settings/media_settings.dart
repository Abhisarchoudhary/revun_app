/// Root response model for media settings API
class MediaSettingsResponse {
  int? statusCode;
  bool? success;
  String? message;
  MediaSettingsData? data;

  MediaSettingsResponse({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  MediaSettingsResponse.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    success = json['success'];
    message = json['message'];
    data = json['data'] != null
        ? MediaSettingsData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

/// Main data model for media settings
class MediaSettingsData {
  String? uploadQuality;
  String? downloadQuality;
  bool? autoDownload;
  AutoDownloadOptions? autoDownloadMobileData;
  AutoDownloadOptions? autoDownloadWifi;

  MediaSettingsData({
    this.uploadQuality,
    this.downloadQuality,
    this.autoDownload,
    this.autoDownloadMobileData,
    this.autoDownloadWifi,
  });

  MediaSettingsData.fromJson(Map<String, dynamic> json) {
    uploadQuality = json['upload_quality'];
    downloadQuality = json['download_quality'];
    autoDownload = json['auto_download'];
    autoDownloadMobileData = json['auto_download_mobile_data'] != null
        ? AutoDownloadOptions.fromJson(json['auto_download_mobile_data'])
        : null;
    autoDownloadWifi = json['auto_download_wifi'] != null
        ? AutoDownloadOptions.fromJson(json['auto_download_wifi'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['upload_quality'] = uploadQuality;
    data['download_quality'] = downloadQuality;
    data['auto_download'] = autoDownload;
    if (autoDownloadMobileData != null) {
      data['auto_download_mobile_data'] = autoDownloadMobileData!.toJson();
    }
    if (autoDownloadWifi != null) {
      data['auto_download_wifi'] = autoDownloadWifi!.toJson();
    }
    return data;
  }

  MediaSettingsData copyWith({
    String? uploadQuality,
    String? downloadQuality,
    bool? autoDownload,
    AutoDownloadOptions? autoDownloadMobileData,
    AutoDownloadOptions? autoDownloadWifi,
  }) {
    return MediaSettingsData(
      uploadQuality: uploadQuality ?? this.uploadQuality,
      downloadQuality: downloadQuality ?? this.downloadQuality,
      autoDownload: autoDownload ?? this.autoDownload,
      autoDownloadMobileData:
          autoDownloadMobileData ?? this.autoDownloadMobileData,
      autoDownloadWifi: autoDownloadWifi ?? this.autoDownloadWifi,
    );
  }
}

/// Auto-download options for photos, audio, videos, documents
class AutoDownloadOptions {
  bool? photos;
  bool? audio;
  bool? videos;
  bool? documents;

  AutoDownloadOptions({
    this.photos,
    this.audio,
    this.videos,
    this.documents,
  });

  AutoDownloadOptions.fromJson(Map<String, dynamic> json) {
    photos = json['photos'];
    audio = json['audio'];
    videos = json['videos'];
    documents = json['documents'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['photos'] = photos;
    data['audio'] = audio;
    data['videos'] = videos;
    data['documents'] = documents;
    return data;
  }

  AutoDownloadOptions copyWith({
    bool? photos,
    bool? audio,
    bool? videos,
    bool? documents,
  }) {
    return AutoDownloadOptions(
      photos: photos ?? this.photos,
      audio: audio ?? this.audio,
      videos: videos ?? this.videos,
      documents: documents ?? this.documents,
    );
  }
}
