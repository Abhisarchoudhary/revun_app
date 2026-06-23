import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Shimmering placeholder shown while a profile photo loads (e.g. right after
/// changing the picture, before the new one arrives).
class ProfilePhotoShimmer extends StatelessWidget {
  const ProfilePhotoShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.grey.shade300,
      ),
    );
  }
}
