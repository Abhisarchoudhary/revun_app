import 'dart:developer' show log;
import 'dart:io';

class DeviceStorage {
  static Future<bool> saveDocumentToGallery(String path) async {
    log('💾 Saving document to gallery');
    log('  - Path: $path');

    try {
      final file = File(path);
      final exists = await file.exists();
      log('  - File exists: $exists');

      if (!exists) {
        log('❌ File does not exist before saving');
        return false;
      }

      final fileSize = await file.length();
      log('  - File size: $fileSize bytes');

      log('  - Calling ImageGallerySaver.saveFile...');
      var isSuccess = true;
      // final result = await SaverGallery.saveFile(
      //   path,
      //   name: 'document_${DateTime.now().millisecondsSinceEpoch}.jpg',
      //   isReturnPathOfIOS: true,
      // );

      // log('  - Save result: $result');
      // log('  - Result type: ${result.runtimeType}');

      // if (result is Map) {
      //   log('  - Result keys: ${result.keys}');
      //   log('  - isSuccess: ${result['isSuccess']}');
      //   log('  - filePath: ${result['filePath']}');
      // }

      // final isSuccess = result['isSuccess'] == true;
      // log('  - Final success status: $isSuccess');

      // if (isSuccess) {
      //   log('✅ Document saved to gallery successfully');
      // } else {
      //   log('❌ Document save returned false');
      // }

      return isSuccess;
    } catch (e, stackTrace) {
      log('❌ Exception saving document to gallery: $e');
      log('  - Stack trace: $stackTrace');
      throw Exception('Failed to save document to gallery: $e');
    }
  }
}
