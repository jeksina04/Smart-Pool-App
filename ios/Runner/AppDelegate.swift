import UIKit
import Flutter
import CoreLocation

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate, CLLocationManagerDelegate {
  private let locationChannelName = "com.smartpool/location"
  private lazy var locationManager: CLLocationManager = {
    let manager = CLLocationManager()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyBest
    return manager
  }()
  private var pendingLocationResults: [FlutterResult] = []

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: locationChannelName,
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        guard let self = self else { return }
        if call.method == "getCurrentLocation" {
          self.handleGetCurrentLocation(result: result)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func currentAuthorizationStatus() -> CLAuthorizationStatus {
    if #available(iOS 14.0, *) {
      return locationManager.authorizationStatus
    } else {
      return CLLocationManager.authorizationStatus()
    }
  }

  private func handleGetCurrentLocation(result: @escaping FlutterResult) {
    let status = currentAuthorizationStatus()
    switch status {
    case .notDetermined:
      pendingLocationResults.append(result)
      locationManager.requestWhenInUseAuthorization()
    case .restricted, .denied:
      result(
        FlutterError(
          code: "PERMISSION_DENIED",
          message: "Location permission denied",
          details: nil
        )
      )
    case .authorizedWhenInUse, .authorizedAlways:
      pendingLocationResults.append(result)
      locationManager.requestLocation()
    @unknown default:
      result(
        FlutterError(
          code: "LOCATION_UNAVAILABLE",
          message: "Unknown location authorization state",
          details: nil
        )
      )
    }
  }

  private func completePendingResults(with location: CLLocation) {
    let results = pendingLocationResults
    pendingLocationResults.removeAll()
    let payload: [String: Any] = [
      "lat": location.coordinate.latitude,
      "lng": location.coordinate.longitude,
      "accuracyMeters": location.horizontalAccuracy >= 0 ? location.horizontalAccuracy : 0.0
    ]
    for result in results {
      result(payload)
    }
  }

  private func failPendingResults(code: String, message: String) {
    let results = pendingLocationResults
    pendingLocationResults.removeAll()
    let error = FlutterError(code: code, message: message, details: nil)
    for result in results {
      result(error)
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    handleAuthorizationChange(currentAuthorizationStatus())
  }

  func locationManager(
    _ manager: CLLocationManager,
    didChangeAuthorization status: CLAuthorizationStatus
  ) {
    handleAuthorizationChange(status)
  }

  private func handleAuthorizationChange(_ status: CLAuthorizationStatus) {
    guard !pendingLocationResults.isEmpty else { return }
    switch status {
    case .authorizedWhenInUse, .authorizedAlways:
      locationManager.requestLocation()
    case .denied, .restricted:
      failPendingResults(code: "PERMISSION_DENIED", message: "Location permission denied")
    default:
      break
    }
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let location = locations.last else {
      failPendingResults(code: "LOCATION_UNAVAILABLE", message: "No GPS fix available")
      return
    }
    completePendingResults(with: location)
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    if let cached = manager.location, abs(cached.timestamp.timeIntervalSinceNow) < 60 {
      completePendingResults(with: cached)
      return
    }
    failPendingResults(code: "LOCATION_UNAVAILABLE", message: error.localizedDescription)
  }
}
