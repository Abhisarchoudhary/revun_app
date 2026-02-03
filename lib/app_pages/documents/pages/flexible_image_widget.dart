import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class FlexibleImageWidget extends StatelessWidget {
  final String? imagePath;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;
  final Widget? errorWidget;

  const FlexibleImageWidget({
    Key? key,
    required this.imagePath,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
  }) : super(key: key);

  /// Check if the path is a network URL
  bool _isNetworkImage(String? path) {
    if (path == null || path.isEmpty) return false;
    return path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('www.');
  }

  /// Build the error widget
  Widget _buildErrorWidget() {
    return errorWidget ??
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.broken_image, color: Colors.grey[600], size: 32),
                const SizedBox(height: 4),
                Text(
                  'Image not available',
                  style: TextStyle(color: Colors.grey[600], fontSize: 11),
                ),
              ],
            ),
          ),
        );
  }

  /// Build the placeholder/loading widget
  Widget _buildPlaceholder() {
    return placeholder ??
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.grey[400]!),
              ),
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    // Handle null or empty path
    if (imagePath == null || imagePath!.isEmpty) {
      return _buildErrorWidget();
    }

    // Handle network images
    if (_isNetworkImage(imagePath)) {
      return CachedNetworkImage(
        imageUrl: imagePath!,
        fit: fit,
        width: width,
        height: height,
        placeholder: (context, url) => _buildPlaceholder(),
        errorWidget: (context, url, error) {
          debugPrint('Error loading network image: $url - $error');
          return _buildErrorWidget();
        },
        // Performance optimizations
        fadeInDuration: const Duration(milliseconds: 200),
        fadeOutDuration: const Duration(milliseconds: 200),
        useOldImageOnUrlChange: true,
        memCacheWidth:
            (width != null && width!.isFinite) ? width!.toInt() : null,
        memCacheHeight:
            (height != null && height!.isFinite) ? height!.toInt() : null,
      );
    }
    // Handle local file images
    else {
      final file = File(imagePath!);

      // Check if file exists for local files
      if (!file.existsSync()) {
        debugPrint('Local file does not exist: $imagePath');
        return _buildErrorWidget();
      }

      return Image.file(
        file,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Error loading local image: $imagePath - $error');
          return _buildErrorWidget();
        },
        // Smooth loading animation
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) {
            return child;
          }
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: child,
          );
        },
      );
    }
  }
}
