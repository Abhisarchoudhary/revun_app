import Flutter
import UIKit
import GoogleMaps
import FirebaseCore
import GoogleSignIn
import Photos

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
    GMSServices.provideAPIKey("AIzaSyCHl2q8AVSHkjv9RfHbzUKxyK4UP8mAv_4")
    
    let controller = window?.rootViewController as! FlutterViewController
    let introVideoChannel = FlutterMethodChannel(
      name: "rypm_app/intro_video",
      binaryMessenger: controller.binaryMessenger
    )
    
    introVideoChannel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
      if call.method == "saveIntroductoryVideo" {
        guard let args = call.arguments as? [String: Any],
              let path = args["path"] as? String else {
          result(FlutterError(code: "INVALID_ARGUMENT", message: "Video path is null", details: nil))
          return
        }
        self.saveVideoToGallery(videoPath: path, result: result)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  private func saveVideoToGallery(videoPath: String, result: @escaping FlutterResult) {
    let fileURL = URL(fileURLWithPath: videoPath)
    
    guard FileManager.default.fileExists(atPath: videoPath) else {
      result(FlutterError(code: "FILE_NOT_FOUND", message: "Video file does not exist", details: nil))
      return
    }
    
    PHPhotoLibrary.requestAuthorization { status in
      guard status == .authorized || status == .limited else {
        DispatchQueue.main.async {
          result(FlutterError(code: "PERMISSION_DENIED", message: "Photo library permission denied", details: nil))
        }
        return
      }
      
      PHPhotoLibrary.shared().performChanges({
        PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: fileURL)
      }) { success, error in
        DispatchQueue.main.async {
          if success {
            result(true)
          } else {
            result(FlutterError(
              code: "SAVE_ERROR",
              message: "Failed to save video: \(error?.localizedDescription ?? "Unknown error")",
              details: nil
            ))
          }
        }
      }
    }
  }
}
