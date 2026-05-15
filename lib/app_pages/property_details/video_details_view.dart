import 'package:flutter/material.dart';
import 'package:revun/app_pages/photos_and_videos/photo_details_view.dart';
import 'package:revun/common_widget/common_appbar.dart';

class VideoDetailsView extends StatelessWidget {
  const VideoDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Owner introduction",),
      body: VideoPlayerScreen(),
    );
  }
}

