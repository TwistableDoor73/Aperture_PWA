import CoreImage
import CoreImage.CIFilterBuiltins
import Flutter
import UIKit
import WatchConnectivity

final class ApertureWatchConnectivityBridge: NSObject, WCSessionDelegate {
  private let channelName = "aperture/watch_connectivity"
  private var session: WCSession?
  private var pendingApplicationContext: [String: Any]?

  override init() {
    super.init()

    guard WCSession.isSupported() else {
      return
    }

    let session = WCSession.default
    self.session = session
    session.delegate = self
    session.activate()
  }

  func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(FlutterError(
          code: "WATCH_BRIDGE_UNAVAILABLE",
          message: "The Apple Watch bridge is unavailable.",
          details: nil
        ))
        return
      }

      switch call.method {
      case "updateProfile":
        guard var profile = call.arguments as? [String: Any],
              let username = profile["username"] as? String,
              !username.isEmpty
        else {
          result(FlutterError(
            code: "INVALID_PROFILE",
            message: "A non-empty username is required to sync the profile.",
            details: nil
          ))
          return
        }
        profile["signedIn"] = true
        guard let profileUrl = profile["profileUrl"] as? String,
              let qrImage = makeQRCodeImage(for: profileUrl)
        else {
          result(FlutterError(
            code: "QR_GENERATION_FAILED",
            message: "The profile QR code could not be generated.",
            details: nil
          ))
          return
        }
        profile["profileQrImage"] = qrImage
        self.updateApplicationContext(profile, result: result)
      case "clearProfile":
        self.updateApplicationContext(["signedIn": false], result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func makeQRCodeImage(for value: String) -> Data? {
    let filter = CIFilter.qrCodeGenerator()
    filter.message = Data(value.utf8)
    filter.correctionLevel = "M"

    guard let output = filter.outputImage else {
      return nil
    }

    let scaledOutput = output.transformed(by: CGAffineTransform(scaleX: 8, y: 8))
    guard let image = CIContext().createCGImage(scaledOutput, from: scaledOutput.extent) else {
      return nil
    }
    return UIImage(cgImage: image).pngData()
  }

  private func updateApplicationContext(
    _ context: [String: Any],
    result: @escaping FlutterResult
  ) {
    guard let session, session.isPaired, session.isWatchAppInstalled else {
      result(false)
      return
    }

    guard session.activationState == .activated else {
      pendingApplicationContext = context
      result(true)
      return
    }

    do {
      try session.updateApplicationContext(context)
      result(true)
    } catch {
      result(FlutterError(
        code: "WATCH_SYNC_FAILED",
        message: error.localizedDescription,
        details: nil
      ))
    }
  }

  private func sendPendingApplicationContext() {
    guard let session,
          session.activationState == .activated,
          let context = pendingApplicationContext
    else {
      return
    }

    do {
      try session.updateApplicationContext(context)
      pendingApplicationContext = nil
    } catch {
      NSLog("Apple Watch profile sync failed: %@", error.localizedDescription)
    }
  }

  func session(
    _ session: WCSession,
    activationDidCompleteWith activationState: WCSessionActivationState,
    error: Error?
  ) {
    if let error {
      NSLog("Apple Watch connectivity activation failed: %@", error.localizedDescription)
      return
    }
    sendPendingApplicationContext()
  }

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) {
    session.activate()
  }
}
