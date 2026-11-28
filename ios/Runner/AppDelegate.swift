import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Opens WhatsApp (https://wa.me/...) or the email app (mailto:...) for the
    // contact card in Settings.
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "HagahaExternalLink") else { return }
    let channel = FlutterMethodChannel(name: "hagaha/external", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "open", let text = call.arguments as? String, let url = URL(string: text) else {
        result(FlutterMethodNotImplemented)
        return
      }
      UIApplication.shared.open(url, options: [:]) { ok in result(ok) }
    }
  }
}
