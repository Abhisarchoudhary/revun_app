import 'dart:developer' show log;
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saver_gallery/saver_gallery.dart';

class DeviceStorage {
  /// Saves an image to the device gallery.
  ///
  /// [path] can be either a local file path or a remote URL. Remote images are
  /// downloaded to a temporary file first, then saved to the gallery.
  static Future<bool> saveDocumentToGallery(String path) async {
    log('💾 Saving document to gallery');
    log('  - Path: $path');

    try {
      // Request the permissions needed to write to the gallery. On Android 13+
      // and iOS these may be no-ops / handled by the OS, so we don't hard-fail
      // when they are denied.
      await Permission.storage.request();
      await Permission.photos.request();

      final bool isRemote =
          path.startsWith('http://') || path.startsWith('https://');

      // Resolve to a local file path the gallery saver can read.
      String localPath = path;
      if (isRemote) {
        localPath = await _downloadToTemp(path);
      }

      final file = File(localPath);
      if (!await file.exists()) {
        log('❌ File does not exist before saving: $localPath');
        return false;
      }
      log('  - File size: ${await file.length()} bytes');

      final fileName =
          'pet_${DateTime.now().millisecondsSinceEpoch}${_extensionFor(localPath)}';

      log('  - Calling SaverGallery.saveFile...');
      final result = await SaverGallery.saveFile(
        filePath: localPath,
        fileName: fileName,
        androidRelativePath: 'Pictures/Revun',
        skipIfExists: false,
      );

      log('  - Save result: $result');
      if (result.isSuccess) {
        log('✅ Document saved to gallery successfully');
        return true;
      }
      log('❌ Document save failed: ${result.errorMessage}');
      return false;
    } catch (e, stackTrace) {
      log('❌ Exception saving document to gallery: $e');
      log('  - Stack trace: $stackTrace');
      return false;
    }
  }

  static Future<String> _downloadToTemp(String url) async {
    final dir = await getTemporaryDirectory();
    final target =
        '${dir.path}/download_${DateTime.now().millisecondsSinceEpoch}${_extensionFor(url)}';
    await Dio().download(url, target);
    return target;
  }

  static String _extensionFor(String path) {
    final clean = path.split('?').first;
    final dotIndex = clean.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex < clean.lastIndexOf('/')) {
      return '.jpg';
    }
    final ext = clean.substring(dotIndex);
    // Guard against absurdly long "extensions" from odd URLs.
    return ext.length <= 5 ? ext : '.jpg';
  }
}
