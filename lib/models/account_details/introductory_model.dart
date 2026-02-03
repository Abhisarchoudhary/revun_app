import 'dart:io';

class IntroductoryVideoModel {
  final String type;
  final IntroductoryVideoData data;

  IntroductoryVideoModel({
    required this.type,
    required this.data,
  });

  Map<String, dynamic> toJson() {
    return {
      "type": type,
      "data": data.toJson(),
    };
  }
}

class IntroductoryVideoData {
  final File? introVideoFile; // store File instead of base64
  final String? introVideoUrl; // optional: store uploaded video URL

  IntroductoryVideoData({
    this.introVideoFile,
    this.introVideoUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      // When saving to backend via multipart, you'll use `introVideoFile`
      // If backend returns a URL, you can save `introVideoUrl`
      "introductory_video": introVideoUrl,
    };
  }
}
