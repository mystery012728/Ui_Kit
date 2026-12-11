import Cocoa
import FlutterMacOS

/// Genuine AppKit host for UI_KIT native presentation APIs on macOS.
public class UiKitMacosPlugin: NSObject, FlutterPlugin {
  private static let channelName = "com.uikit.native"
  private static let apiVersion = 1

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: registrar.messenger
    )
    let instance = UiKitMacosPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isAvailable":
      result(true)
    case "getCapabilities":
      result(Self.capabilities())
    case "showAlert":
      guard let args = call.arguments as? [String: Any] else {
        result(FlutterError(code: "bad_args", message: "Expected map", details: nil))
        return
      }
      showAlert(args: args, result: result)
    case "showActionSheet":
      // macOS uses the same alert path with a sheet-style NSAlert.
      guard let args = call.arguments as? [String: Any] else {
        result(FlutterError(code: "bad_args", message: "Expected map", details: nil))
        return
      }
      showAlert(args: args, result: result, asSheet: true)
    case "share":
      guard let args = call.arguments as? [String: Any],
            let text = args["text"] as? String else {
        result(FlutterError(code: "bad_args", message: "Expected text", details: nil))
        return
      }
      share(text: text, result: result)
    case "getPlatformVersion":
      result("macOS " + ProcessInfo.processInfo.operatingSystemVersionString)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private static func capabilities() -> [String: Any] {
    let version = ProcessInfo.processInfo.operatingSystemVersionString
    return [
      "platform": "macos",
      "osVersion": version,
      "apiVersion": apiVersion,
      "features": [
        "alert": true,
        "actionSheet": true,
        "share": true,
        "liquidGlass": false,
        "systemMaterial": true,
      ],
      "nativeComponents": [
        "UIKitDialog",
        "UIKitAlert",
        "UIKitActionSheet",
        "UIKitShareSheet",
      ],
    ]
  }

  private func showAlert(
    args: [String: Any],
    result: @escaping FlutterResult,
    asSheet: Bool = false
  ) {
    let alert = NSAlert()
    alert.messageText = args["title"] as? String ?? ""
    if let message = args["message"] as? String {
      alert.informativeText = message
    }
    let actions = (args["actions"] as? [[String: Any]]) ?? []
    var ids: [String] = []
    if actions.isEmpty {
      alert.addButton(withTitle: "OK")
      ids.append("ok")
    } else {
      for action in actions.prefix(3) {
        let title = action["title"] as? String ?? "Action"
        let id = action["id"] as? String ?? UUID().uuidString
        alert.addButton(withTitle: title)
        ids.append(id)
      }
    }

    let response: NSApplication.ModalResponse
    if asSheet, let window = NSApp.keyWindow {
      alert.beginSheetModal(for: window) { response in
        let index = response.rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
        if index >= 0 && index < ids.count {
          result(ids[index])
        } else {
          result(nil)
        }
      }
      return
    } else {
      response = alert.runModal()
    }
    let index = response.rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
    if index >= 0 && index < ids.count {
      result(ids[index])
    } else {
      result(nil)
    }
  }

  private func share(text: String, result: @escaping FlutterResult) {
    let picker = NSSharingServicePicker(items: [text])
    if let view = NSApp.keyWindow?.contentView {
      picker.show(relativeTo: view.bounds, of: view, preferredEdge: .minY)
    }
    result(nil)
  }
}
