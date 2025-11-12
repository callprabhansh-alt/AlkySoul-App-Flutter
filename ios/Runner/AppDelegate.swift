import UIKit
import Flutter
import UserNotifications
import AVFoundation

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    let dndChannel = FlutterMethodChannel(name: "com.example.mighty_meditation/dnd",
                                          binaryMessenger: controller.binaryMessenger)

    dndChannel.setMethodCallHandler({
        (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
        if call.method == "enableDND" {
            self.enableDND(result: result)
        } else if call.method == "disableDND" {
            self.disableDND(result: result)
        } else {
            result(FlutterMethodNotImplemented)
        }
    })

    // Configure audio session to allow playback when app is active
    configureAudioSession()

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func configureAudioSession() {
    do {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try audioSession.setActive(true)
    } catch {
        print("Failed to set audio session category: \(error)")
    }
  }

  private func enableDND(result: @escaping FlutterResult) {
      // Request notification permissions first
      UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
          if granted {
              if #available(iOS 15.0, *) {
                  DispatchQueue.main.async {
                      // Since we can't directly enable Focus/DND programmatically,
                      // guide the user to set up a specific Focus mode that allows media
                      let alert = UIAlertController(
                          title: "Enable Focus Mode",
                          message: "To allow music while blocking notifications:\n\n1. Open Control Center\n2. Tap Focus\n3. Select 'Do Not Disturb'\n4. In Settings > Focus > Do Not Disturb, ensure 'Allow Media' is enabled",
                          preferredStyle: .alert)

                      // Add action to open Settings directly
                      alert.addAction(UIAlertAction(title: "Open Settings", style: .default) { _ in
                          if let url = URL(string: UIApplication.openSettingsURLString) {
                              UIApplication.shared.open(url)
                          }
                      })

                      alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
                      UIApplication.shared.windows.first?.rootViewController?.present(alert, animated: true)

                      // We'll configure our audio session to allow media playback
                      self.configureAudioSession()
                      result(true)
                  }
              } else {
                  // For older iOS versions
                  DispatchQueue.main.async {
                      self.configureAudioSession()
                      result(false)
                  }
              }
          } else {
              DispatchQueue.main.async {
                  result(false)
              }
          }
      }
  }

  private func disableDND(result: @escaping FlutterResult) {
      // Similar limitations as enableDND
      DispatchQueue.main.async {
          // Show guidance to disable Focus mode
          let alert = UIAlertController(
              title: "Disable Focus Mode",
              message: "To disable Do Not Disturb/Focus mode, please open Control Center and tap on the active Focus mode to turn it off.",
              preferredStyle: .alert)
          alert.addAction(UIAlertAction(title: "OK", style: .default))
          UIApplication.shared.windows.first?.rootViewController?.present(alert, animated: true)
          result(true)
      }
  }

  override func applicationDidBecomeActive(_ application: UIApplication) {
      super.applicationDidBecomeActive(application)
      // Reconfigure audio session when app becomes active
      configureAudioSession()

      // Request DND mode
      let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
      let dndChannel = FlutterMethodChannel(name: "com.example.mighty_meditation/dnd",
                                           binaryMessenger: controller.binaryMessenger)
      dndChannel.invokeMethod("enableDND", arguments: nil)
  }

  override func applicationWillResignActive(_ application: UIApplication) {
      super.applicationWillResignActive(application)
      let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
      let dndChannel = FlutterMethodChannel(name: "com.example.mighty_meditation/dnd",
                                           binaryMessenger: controller.binaryMessenger)
      dndChannel.invokeMethod("disableDND", arguments: nil)
  }
}