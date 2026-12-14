import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// When the device was last locked (ms since 1970). Strict mode treats a
  /// lock as staying, not as leaving the app.
  private var lastLockAt: Double = 0

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    NotificationCenter.default.addObserver(
      forName: UIApplication.protectedDataWillBecomeUnavailableNotification,
      object: nil, queue: .main
    ) { [weak self] _ in
      self?.lastLockAt = Date().timeIntervalSince1970 * 1000
      // The phone was locked, not left: drop the "come back" warning.
      UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["2"])
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "StudyMateStrict") else { return }
    let surfaces = FlutterMethodChannel(name: "study_mate/surfaces", binaryMessenger: registrar.messenger())
    surfaces.setMethodCallHandler { call, result in
      if call.method == "sharedDir" {
        result(FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: SurfaceData.group)?.path)
      } else if call.method == "update", let json = call.arguments as? String {
        FocusSurfaces.update(json)
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    let channel = FlutterMethodChannel(name: "study_mate/strict", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "lastLockAt": result(self?.lastLockAt ?? 0)
      case "isScreenOn": result(UIApplication.shared.isProtectedDataAvailable)
      default: result(FlutterMethodNotImplemented)
      }
    }
  }
}
