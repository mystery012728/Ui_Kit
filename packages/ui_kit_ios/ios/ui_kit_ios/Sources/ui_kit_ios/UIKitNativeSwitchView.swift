import Flutter
import SwiftUI
import UIKit

// MARK: - Factory

final class UIKitNativeSwitchViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger
  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?)
    -> FlutterPlatformView
  {
    UIKitNativeSwitchPlatformView(
      frame: frame, viewId: viewId,
      args: args as? [String: Any] ?? [:], messenger: messenger)
  }
}

// MARK: - Platform view

final class UIKitNativeSwitchPlatformView: NSObject, FlutterPlatformView {
  private let container = UIView()
  private let channel: FlutterMethodChannel
  private let model: UIKitNativeSwitchModel
  private var host: UIViewController?

  init(frame: CGRect, viewId: Int64, args: [String: Any], messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "\(UiKitIosPlugin.switchViewType)/\(viewId)", binaryMessenger: messenger)
    model = UIKitNativeSwitchModel(args: args)
    container.backgroundColor = .clear

    super.init()

    model.onChanged = { [weak channel] value in
      channel?.invokeMethod("onChanged", arguments: value)
    }

    if #available(iOS 16.0, *) {
      let hosting = UIHostingController(rootView: UIKitNativeSwitchRoot(model: model))
      hosting.view.backgroundColor = .clear
      hosting.view.frame = container.bounds
      hosting.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      container.addSubview(hosting.view)
      host = hosting
    }

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { result(nil); return }
      switch call.method {
      case "setValue":
        if let v = call.arguments as? Bool { self.model.isOn = v }
        result(nil)
      case "updateConfig":
        self.model.apply(args: call.arguments as? [String: Any] ?? [:])
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView { container }
}

// MARK: - SwiftUI

final class UIKitNativeSwitchModel: ObservableObject {
  @Published var isOn: Bool
  @Published var tint: UIColor?
  var onChanged: ((Bool) -> Void)?

  init(args: [String: Any]) {
    isOn = args["value"] as? Bool ?? false
    tint = UIKitNativeColor.fromARGB(args["tint"] as? Int)
  }

  func apply(args: [String: Any]) {
    isOn = args["value"] as? Bool ?? isOn
    tint = UIKitNativeColor.fromARGB(args["tint"] as? Int)
  }
}

@available(iOS 16.0, *)
struct UIKitNativeSwitchRoot: View {
  @ObservedObject var model: UIKitNativeSwitchModel

  var body: some View {
    Toggle(
      "",
      isOn: Binding(
        get: { model.isOn },
        set: { newValue in
          model.isOn = newValue
          model.onChanged?(newValue)
        })
    )
    .labelsHidden()
    .tint(model.tint.map { Color(uiColor: $0) })
  }
}
