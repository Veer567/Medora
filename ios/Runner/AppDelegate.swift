import Flutter
import GoogleMaps
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var mapsApiKeyConfigured = false

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let rawKey = Bundle.main.object(forInfoDictionaryKey: "GoogleMapsApiKey") as? String {
      let trimmed = rawKey.trimmingCharacters(in: .whitespacesAndNewlines)
      if !trimmed.isEmpty && !trimmed.contains("$(") && !trimmed.contains("YOUR_") {
        GMSServices.provideAPIKey(trimmed)
        mapsApiKeyConfigured = true
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "com.vir.medirem/platform_info",
      binaryMessenger: engineBridge.messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "isGoogleMapsConfigured" {
        result(self?.mapsApiKeyConfigured ?? false)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
