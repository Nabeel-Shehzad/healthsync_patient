import UIKit
import Flutter
import GoogleMaps
import flutter_local_notifications


@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
       FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { (registry) in
           GeneratedPluginRegistrant.register(with: registry)
       }
       GeneratedPluginRegistrant.register(with: self)

       if #available(iOS 10.0, *) {
         UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
       }

       GMSServices.provideAPIKey("AIzaSyBy9iuRXRKU1P_5OAsJfRO87of4p33SA-E")

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
