import AdSupport
import AppTrackingTransparency
import Flutter
import UIKit
import WebKit

public class AdSignalsCorePlugin: NSObject, FlutterPlugin {
  private var userAgentWebView: WKWebView?
  private var pendingIdfaResult: FlutterResult?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "ad_signals_core",
      binaryMessenger: registrar.messenger()
    )
    let instance = AdSignalsCorePlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getSignals":
      readUserAgent { userAgent in
        result(self.collectSignals(userAgent: userAgent))
      }
    case "getSignalValue":
      let arguments = call.arguments as? [String: Any]
      let key = arguments?["key"] as? String
      readSignalValue(key: key, result: result)
    case "requestPermission":
      let arguments = call.arguments as? [String: Any]
      let permission = arguments?["permission"] as? String
      requestPermission(permission, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func collectSignals(userAgent: String?) -> [String: Any?] {
    return [
      "idfv": clean(UIDevice.current.identifierForVendor?.uuidString),
      "idfa": readIdfa(),
      "androidId": nil,
      "oaid": nil,
      "userAgent": userAgent,
      "packageName": Bundle.main.bundleIdentifier,
      "ipAddress": readIpAddress(),
    ]
  }

  private func readSignalValue(key: String?, result: @escaping FlutterResult) {
    switch key {
    case "idfv":
      result(clean(UIDevice.current.identifierForVendor?.uuidString))
    case "idfa":
      readIdfaWithAuthorization(result: result)
    case "userAgent":
      readUserAgent { result($0) }
    case "packageName":
      result(Bundle.main.bundleIdentifier)
    case "ipAddress":
      result(readIpAddress())
    case "androidId", "oaid":
      result(nil)
    default:
      result(nil)
    }
  }

  private func readIdfaWithAuthorization(result: @escaping FlutterResult) {
    if #available(iOS 14, *) {
      let status = ATTrackingManager.trackingAuthorizationStatus
      if status == .authorized {
        result(readIdfa())
        return
      }
      if status == .denied || status == .restricted {
        result(nil)
        return
      }
      guard Bundle.main.object(forInfoDictionaryKey: "NSUserTrackingUsageDescription") != nil else {
        result(nil)
        return
      }
      guard pendingIdfaResult == nil else {
        result(nil)
        return
      }
      pendingIdfaResult = result
      ATTrackingManager.requestTrackingAuthorization { status in
        DispatchQueue.main.async {
          let pendingResult = self.pendingIdfaResult
          self.pendingIdfaResult = nil
          pendingResult?(status == .authorized ? self.readIdfa() : nil)
        }
      }
    } else {
      result(readIdfa())
    }
  }

  private func requestPermission(_ permission: String?, result: @escaping FlutterResult) {
    guard permission == "tracking" else {
      result(false)
      return
    }
    requestTrackingAuthorization(result: result)
  }

  private func requestTrackingAuthorization(result: @escaping FlutterResult) {
    if #available(iOS 14, *) {
      let status = ATTrackingManager.trackingAuthorizationStatus
      if status == .authorized {
        result(true)
        return
      }
      if status == .denied || status == .restricted {
        result(false)
        return
      }
      guard Bundle.main.object(forInfoDictionaryKey: "NSUserTrackingUsageDescription") != nil else {
        result(false)
        return
      }
      ATTrackingManager.requestTrackingAuthorization { status in
        DispatchQueue.main.async {
          result(status == .authorized)
        }
      }
    } else {
      result(ASIdentifierManager.shared().isAdvertisingTrackingEnabled)
    }
  }

  private func readIdfa() -> String? {
    if #available(iOS 14, *) {
      guard ATTrackingManager.trackingAuthorizationStatus == .authorized else {
        return nil
      }
    } else if !ASIdentifierManager.shared().isAdvertisingTrackingEnabled {
      return nil
    }
    return cleanAdvertisingId(ASIdentifierManager.shared().advertisingIdentifier.uuidString)
  }

  private func readUserAgent(completion: @escaping (String?) -> Void) {
    DispatchQueue.main.async {
      let webView = WKWebView(frame: .zero)
      self.userAgentWebView = webView
      webView.evaluateJavaScript("navigator.userAgent") { value, _ in
        self.userAgentWebView = nil
        completion(self.clean(value as? String))
      }
    }
  }

  private func readIpAddress() -> String? {
    var interfaces: UnsafeMutablePointer<ifaddrs>?
    guard getifaddrs(&interfaces) == 0, let first = interfaces else {
      return nil
    }
    defer { freeifaddrs(interfaces) }

    for pointer in sequence(first: first, next: { $0.pointee.ifa_next }) {
      let interface = pointer.pointee
      let address = interface.ifa_addr.pointee
      guard address.sa_family == UInt8(AF_INET) else {
        continue
      }
      let name = String(cString: interface.ifa_name)
      guard name == "en0" || name.hasPrefix("pdp_ip") else {
        continue
      }
      var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
      let result = getnameinfo(
        interface.ifa_addr,
        socklen_t(address.sa_len),
        &hostname,
        socklen_t(hostname.count),
        nil,
        0,
        NI_NUMERICHOST
      )
      if result == 0 {
        return clean(String(cString: hostname))
      }
    }
    return nil
  }

  private func cleanAdvertisingId(_ value: String?) -> String? {
    guard let value = clean(value), value != "00000000-0000-0000-0000-000000000000" else {
      return nil
    }
    return value
  }

  private func clean(_ value: String?) -> String? {
    guard let text = value?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else {
      return nil
    }
    return text
  }
}
