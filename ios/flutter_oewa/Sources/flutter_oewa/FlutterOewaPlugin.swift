import Flutter
import INFOnlineLibrary
import IOMbLibrary
import UIKit

public class FlutterOewaPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "flutter_oewa", binaryMessenger: registrar.messenger())
    let instance = FlutterOewaPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]

    switch call.method {
    case "initIOLSession":
      guard let offerIdentifier = args?["offerIdentifier"] as? String else {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing or invalid 'offerIdentifier' argument.",
            details: nil
          )
        )
        return
      }
      let debugMode = args?["debugMode"] as? Bool
      setDebugLevel(enable: debugMode == true)

      IOLSession.defaultSession(for: .OEWA).start(
        withOfferIdentifier: offerIdentifier,
        privacyType: .LIN
      )
      result("true")

    case "startSession":
      guard let offerIdentifier = args?["offerIdentifier"] as? String else {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing or invalid 'offerIdentifier' argument.",
            details: nil
          )
        )
        return
      }

      IOLSession.defaultSession(for: .OEWA).start(
        withOfferIdentifier: offerIdentifier,
        privacyType: .LIN
      )
      result("true")

    case "terminateSession":
      IOLSession.defaultSession(for: .OEWA).terminateSession()
      result("true")

    case "sendLoggedEvents":
      IOLSession.defaultSession(for: .OEWA).sendLoggedEvents()
      result("true")

    case "setDebugModeEnabled":
      guard let enable = args?["enable"] as? Bool else {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing or invalid 'enable' argument.",
            details: nil
          )
        )
        return
      }

      setDebugLevel(enable: enable)
      result("true")

    case "logEvent":
      guard
        let identifier = args?["identifier"] as? String,
        let state = args?["state"] as? String
      else {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing or invalid 'identifier' or 'state' argument.",
            details: nil
          )
        )
        return
      }

      let category = args?["category"] as? String
      let comment = args?["comment"] as? String
      let customParams = args?["customParams"] as? [String: String]

      let event = EventHelper.getIOLEventFromString(
        eventname: "\(identifier).\(state)",
        category: category,
        comment: comment,
        customParams: customParams
      )

      IOLSession.defaultSession(for: .OEWA).logEvent(event)
      result("true")

    case "initConsentFreeSession":
      guard
        let offerIdentifier = args?["offerIdentifier"] as? String,
        let baseUrl = (args?["baseUrl"] as? String).flatMap(URL.init(string:))
      else {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing or invalid 'offerIdentifier' or 'baseUrl' argument.",
            details: nil
          )
        )
        return
      }

      IOMBSession.defaultSession(for: .iomb_at).start(
        with: IOMBSessionConfiguration(offerIdentifier: offerIdentifier, baseURL: baseUrl)
      )
      result("true")

    case "terminateConsentFreeSession":
      IOMBSession.defaultSession(for: .iomb_at).terminateSession()
      result("true")

    case "logConsentFreePageView":
      IOMBSession.defaultSession(for: .iomb_at).logEvent(
        IOMBViewEvent(
          type: .appeared,
          category: args?["category"] as? String,
          comment: args?["comment"] as? String
        )
      )
      result("true")

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Depending on the enable parameter, enables or disables debug logging of both SDKs.
  private func setDebugLevel(enable: Bool) {
    IOLLogging.setDebugLogLevel(enable ? .trace : .off)
    IOMBLogging.setDebugLogLevel(enable ? .trace : .off)
  }
}
