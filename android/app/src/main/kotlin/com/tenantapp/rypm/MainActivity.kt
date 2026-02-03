package com.tenantapp.rypm

import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream

class MainActivity : FlutterActivity() {
    private val CHANNEL = "rypm_app/intro_video"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveIntroductoryVideo" -> {
                    val path = call.argument<String>("path")
                    if (path != null) {
                        saveVideoToGallery(path, result)
                    } else {
                        result.error("INVALID_ARGUMENT", "Video path is null", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun saveVideoToGallery(videoPath: String, result: MethodChannel.Result) {
        try {
            val videoFile = File(videoPath)
            if (!videoFile.exists()) {
                result.error("FILE_NOT_FOUND", "Video file does not exist", null)
                return
            }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                // Android 10+ (API 29+) - Use MediaStore
                val contentValues = ContentValues().apply {
                    put(MediaStore.Video.Media.DISPLAY_NAME, videoFile.name)
                    put(MediaStore.Video.Media.MIME_TYPE, "video/mp4")
                    put(MediaStore.Video.Media.RELATIVE_PATH, "Movies/RYPM")
                }

                val uri = contentResolver.insert(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, contentValues)
                
                if (uri != null) {
                    contentResolver.openOutputStream(uri)?.use { outputStream ->
                        FileInputStream(videoFile).use { inputStream ->
                            inputStream.copyTo(outputStream)
                        }
                    }
                    
                    // Notify media scanner
                    val mediaScanIntent = Intent(Intent.ACTION_MEDIA_SCANNER_SCAN_FILE)
                    mediaScanIntent.data = uri
                    sendBroadcast(mediaScanIntent)
                    
                    result.success(true)
                } else {
                    result.error("INSERT_FAILED", "Failed to insert video into MediaStore", null)
                }
            } else {
                // Android 9 and below - Legacy method
                val moviesDir = android.os.Environment.getExternalStoragePublicDirectory(
                    android.os.Environment.DIRECTORY_MOVIES
                )
                val rypmDir = File(moviesDir, "RYPM")
                if (!rypmDir.exists()) {
                    rypmDir.mkdirs()
                }

                val destFile = File(rypmDir, videoFile.name)
                videoFile.copyTo(destFile, overwrite = true)

                // Notify media scanner
                val mediaScanIntent = Intent(Intent.ACTION_MEDIA_SCANNER_SCAN_FILE)
                mediaScanIntent.data = Uri.fromFile(destFile)
                sendBroadcast(mediaScanIntent)

                result.success(true)
            }
        } catch (e: Exception) {
            result.error("SAVE_ERROR", "Failed to save video: ${e.message}", null)
        }
    }
}