import UIKit
import Flutter
import Firebase

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    
    // Explicitly load your custom-named config file
    guard let path = Bundle.main.path(forResource: "GoogleService-Info-2", ofType: "plist"),
          let options = FirebaseOptions(contentsOfFile: path) else {
        fatalError("GoogleService-Info-2.plist not found")
    }
    FirebaseApp.configure(options: options)
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}