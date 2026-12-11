import Flutter
import UIKit

/// Genuine UIKit host for UI_KIT native presentation APIs.
public class UiKitIosPlugin: NSObject, FlutterPlugin {
  private static let channelName = "com.uikit.native"
  private static let apiVersion = 1

  /// Chrome-only glass backdrops (Flutter child layered on top).
  private static let glassChromeViewTypes = [
    "com.uikit.native/glass",
    "com.uikit.native/glass_button",
    "com.uikit.native/glass_control",
    "com.uikit.native/glass_bar",
    "com.uikit.native/glass_slider",
  ]

  /// Full native SwiftUI / UIKit controls (label + SF Symbol + glass + touch).
  static let buttonViewType = "com.uikit.native/button"
  static let iconButtonViewType = "com.uikit.native/icon_button"
  static let tabBarViewType = "com.uikit.native/tab_bar"
  static let switchViewType = "com.uikit.native/switch"
  static let checkboxViewType = "com.uikit.native/checkbox"
  static let sliderViewType = "com.uikit.native/slider"
  static let stepperViewType = "com.uikit.native/stepper"
  static let segmentedViewType = "com.uikit.native/segmented"
  static let textFieldViewType = "com.uikit.native/text_field"
  static let searchBarViewType = "com.uikit.native/search_bar"
  static let progressViewType = "com.uikit.native/progress"
  static let activityIndicatorViewType = "com.uikit.native/activity_indicator"
  static let menuViewType = "com.uikit.native/menu"
  static let toolbarViewType = "com.uikit.native/toolbar"
  static let buttonGroupViewType = "com.uikit.native/button_group"
  static let datePickerViewType = "com.uikit.native/date_picker"
  static let colorPickerViewType = "com.uikit.native/color_picker"
  static let containerViewType = "com.uikit.native/container"

  /// Native sheet / alert / popover bridge on `com.uikit.native/presenter`.
  private static var presenter: UIKitNativePresenter?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: registrar.messenger()
    )
    let instance = UiKitIosPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)

    let messenger = registrar.messenger()
    let chromeFactory = UIKitGlassEffectViewFactory(messenger: messenger)
    for typeId in glassChromeViewTypes {
      registrar.register(chromeFactory, withId: typeId)
    }

    registrar.register(
      UIKitNativeButtonViewFactory(messenger: messenger),
      withId: buttonViewType
    )
    registrar.register(
      UIKitNativeIconButtonViewFactory(messenger: messenger),
      withId: iconButtonViewType
    )
    registrar.register(
      UIKitNativeTabBarViewFactory(
        messenger: messenger,
        hostViewController: registrar.viewController
      ),
      withId: tabBarViewType
    )

    let controlFactories: [(FlutterPlatformViewFactory, String)] = [
      (UIKitNativeSwitchViewFactory(messenger: messenger), switchViewType),
      (UIKitNativeCheckboxViewFactory(messenger: messenger), checkboxViewType),
      (UIKitNativeSliderViewFactory(messenger: messenger), sliderViewType),
      (UIKitNativeStepperViewFactory(messenger: messenger), stepperViewType),
      (UIKitNativeSegmentedViewFactory(messenger: messenger), segmentedViewType),
      (UIKitNativeTextFieldViewFactory(messenger: messenger), textFieldViewType),
      (UIKitNativeSearchBarViewFactory(messenger: messenger), searchBarViewType),
      (UIKitNativeProgressViewFactory(messenger: messenger), progressViewType),
      (
        UIKitNativeActivityIndicatorViewFactory(messenger: messenger),
        activityIndicatorViewType
      ),
      (UIKitNativeMenuViewFactory(messenger: messenger), menuViewType),
      (UIKitNativeToolbarViewFactory(messenger: messenger), toolbarViewType),
      (UIKitNativeButtonGroupViewFactory(messenger: messenger), buttonGroupViewType),
      (UIKitNativeDatePickerViewFactory(messenger: messenger), datePickerViewType),
      (UIKitNativeColorPickerViewFactory(messenger: messenger), colorPickerViewType),
      (UIKitNativeContainerViewFactory(messenger: messenger), containerViewType),
    ]
    for (factory, typeId) in controlFactories {
      registrar.register(factory, withId: typeId)
    }

    presenter = UIKitNativePresenter(
      messenger: messenger,
      viewController: registrar.viewController
    )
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
      guard let args = call.arguments as? [String: Any] else {
        result(FlutterError(code: "bad_args", message: "Expected map", details: nil))
        return
      }
      showActionSheet(args: args, result: result)
    case "share":
      guard let args = call.arguments as? [String: Any],
            let text = args["text"] as? String else {
        result(FlutterError(code: "bad_args", message: "Expected text", details: nil))
        return
      }
      share(text: text, subject: args["subject"] as? String, result: result)
    case "getPlatformVersion":
      result("iOS " + UIDevice.current.systemVersion)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private static func capabilities() -> [String: Any] {
    let version = UIDevice.current.systemVersion
    let liquidGlass = supportsLiquidGlass()
    return [
      "platform": "ios",
      "osVersion": version,
      "apiVersion": apiVersion,
      "features": [
        "alert": true,
        "actionSheet": true,
        "share": true,
        "liquidGlass": liquidGlass,
        "systemMaterial": true,
        "haptics": true,
      ],
      "nativeComponents": liquidGlass
        ? [
          "UIKitDialog",
          "UIKitAlert",
          "UIKitActionSheet",
          "UIKitShareSheet",
          "UIKitGlass",
          "UIKitButton",
          "UIKitIconButton",
          "UIKitFloatingActionButton",
          "UIKitSlider",
          "UIKitRangeSlider",
          "UIKitSwitch",
          "UIKitSegmentedControl",
          "UIKitStepper",
          "UIKitNavigationBar",
          "UIKitTabBar",
          "UIKitCheckbox",
          "UIKitTextField",
          "UIKitSecureField",
          "UIKitSearchField",
          "UIKitProgress",
          "UIKitActivityIndicator",
          "UIKitMenu",
          "UIKitToolbar",
          "UIKitButtonGroup",
          "UIKitDatePicker",
          "UIKitColorPicker",
          "UIKitGlassContainer",
          "UIKitSheet",
          "UIKitPopover",
        ]
        : [
          "UIKitDialog",
          "UIKitAlert",
          "UIKitActionSheet",
          "UIKitShareSheet",
          "UIKitGlass",
        ],
    ]
  }

  /// Liquid Glass is an OS system material. We only report true when the
  /// runtime OS advertises the API (iOS 26+). We never claim Flutter blur
  /// as Liquid Glass.
  private static func supportsLiquidGlass() -> Bool {
    if #available(iOS 26.0, *) {
      return true
    }
    return false
  }

  private func showAlert(args: [String: Any], result: @escaping FlutterResult) {
    guard let presenter = topViewController() else {
      result(FlutterError(code: "no_vc", message: "No presenter", details: nil))
      return
    }
    let title = args["title"] as? String ?? ""
    let message = args["message"] as? String
    let actions = (args["actions"] as? [[String: Any]]) ?? []

    let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
    if actions.isEmpty {
      alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
        result(nil)
      })
    } else {
      for action in actions {
        let id = action["id"] as? String ?? UUID().uuidString
        let actionTitle = action["title"] as? String ?? "Action"
        let role = action["role"] as? String ?? "normal"
        let style: UIAlertAction.Style
        switch role {
        case "destructive": style = .destructive
        case "cancel": style = .cancel
        default: style = .default
        }
        alert.addAction(UIAlertAction(title: actionTitle, style: style) { _ in
          result(id)
        })
      }
    }
    presenter.present(alert, animated: true)
  }

  private func showActionSheet(args: [String: Any], result: @escaping FlutterResult) {
    guard let presenter = topViewController() else {
      result(FlutterError(code: "no_vc", message: "No presenter", details: nil))
      return
    }
    let title = args["title"] as? String
    let message = args["message"] as? String
    let actions = (args["actions"] as? [[String: Any]]) ?? []
    let cancel = args["cancelAction"] as? [String: Any]

    let sheet = UIAlertController(title: title, message: message, preferredStyle: .actionSheet)
    for action in actions {
      let id = action["id"] as? String ?? UUID().uuidString
      let actionTitle = action["title"] as? String ?? "Action"
      let role = action["role"] as? String ?? "normal"
      let style: UIAlertAction.Style = role == "destructive" ? .destructive : .default
      sheet.addAction(UIAlertAction(title: actionTitle, style: style) { _ in
        result(id)
      })
    }
    if let cancel {
      let id = cancel["id"] as? String ?? "cancel"
      let cancelTitle = cancel["title"] as? String ?? "Cancel"
      sheet.addAction(UIAlertAction(title: cancelTitle, style: .cancel) { _ in
        result(id)
      })
    }

    if let pop = sheet.popoverPresentationController {
      pop.sourceView = presenter.view
      pop.sourceRect = CGRect(
        x: presenter.view.bounds.midX,
        y: presenter.view.bounds.midY,
        width: 1,
        height: 1
      )
      pop.permittedArrowDirections = []
    }

    presenter.present(sheet, animated: true)
  }

  private func share(text: String, subject: String?, result: @escaping FlutterResult) {
    guard let presenter = topViewController() else {
      result(FlutterError(code: "no_vc", message: "No presenter", details: nil))
      return
    }
    var items: [Any] = [text]
    if let subject, !subject.isEmpty {
      items.append(subject)
    }
    let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
    if let pop = activity.popoverPresentationController {
      pop.sourceView = presenter.view
      pop.sourceRect = CGRect(
        x: presenter.view.bounds.midX,
        y: presenter.view.bounds.midY,
        width: 1,
        height: 1
      )
    }
    presenter.present(activity, animated: true) {
      result(nil)
    }
  }

  private func topViewController(
    base: UIViewController? = {
      let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
      for scene in scenes {
        if let key = scene.windows.first(where: { $0.isKeyWindow }) {
          return key.rootViewController
        }
      }
      return scenes.first?.windows.first?.rootViewController
    }()
  ) -> UIViewController? {
    if let nav = base as? UINavigationController {
      return topViewController(base: nav.visibleViewController)
    }
    if let tab = base as? UITabBarController {
      return topViewController(base: tab.selectedViewController)
    }
    if let presented = base?.presentedViewController {
      return topViewController(base: presented)
    }
    return base
  }
}
