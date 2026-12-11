import Flutter
import SwiftUI
import UIKit

// MARK: - Factory

final class UIKitNativeButtonViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    UIKitNativeButtonPlatformView(
      frame: frame,
      viewId: viewId,
      args: args as? [String: Any] ?? [:],
      messenger: messenger
    )
  }
}

// MARK: - Platform view

final class UIKitNativeButtonPlatformView: NSObject, FlutterPlatformView {
  private let container = UIView()
  private let channel: FlutterMethodChannel
  private let model: UIKitNativeButtonModel
  private var host: UIViewController?

  init(
    frame: CGRect,
    viewId: Int64,
    args: [String: Any],
    messenger: FlutterBinaryMessenger
  ) {
    channel = FlutterMethodChannel(
      name: "\(UiKitIosPlugin.buttonViewType)/\(viewId)",
      binaryMessenger: messenger
    )
    model = UIKitNativeButtonModel(args: args)
    container.backgroundColor = .clear
    super.init()

    model.onPressed = { [weak channel] in
      channel?.invokeMethod("onPressed", arguments: nil)
    }

    if #available(iOS 16.0, *) {
      let hosting = UIHostingController(rootView: UIKitNativeButtonRoot(model: model))
      hosting.view.backgroundColor = .clear
      hosting.view.frame = container.bounds
      hosting.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      container.addSubview(hosting.view)
      host = hosting
    }

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(nil)
        return
      }
      switch call.method {
      case "getIntrinsicSize":
        result(self.intrinsicSize())
      case "updateConfig":
        self.model.apply(args: call.arguments as? [String: Any] ?? [:])
        DispatchQueue.main.async { result(self.intrinsicSize()) }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func intrinsicSize() -> [String: Double] {
    guard let host else { return ["width": 120, "height": 48] }
    let unbounded = CGSize(
      width: CGFloat.greatestFiniteMagnitude,
      height: CGFloat.greatestFiniteMagnitude
    )
    if #available(iOS 16.0, *),
      let hosting = host as? UIHostingController<UIKitNativeButtonRoot>
    {
      let size = hosting.sizeThatFits(in: unbounded)
      return ["width": Double(ceil(size.width)), "height": Double(ceil(size.height))]
    }
    let view = host.view!
    view.setNeedsLayout()
    view.layoutIfNeeded()
    let size = view.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
    return ["width": Double(size.width), "height": Double(size.height)]
  }

  func view() -> UIView { container }
}

// MARK: - Model

final class UIKitNativeButtonModel: ObservableObject {
  @Published var title: String
  @Published var leadingSymbol: String?
  @Published var trailingSymbol: String?
  @Published var tint: UIColor?
  @Published var labelColor: UIColor?
  @Published var cornerRadius: CGFloat?
  @Published var interactive: Bool
  @Published var enabled: Bool
  @Published var respectAccessibility: Bool
  var onPressed: (() -> Void)?

  init(args: [String: Any]) {
    title = args["title"] as? String ?? "Button"
    leadingSymbol = args["leadingSymbol"] as? String
    trailingSymbol = args["trailingSymbol"] as? String
    tint = UIKitNativeColor.fromARGB(args["tint"] as? Int)
    labelColor = UIKitNativeColor.fromARGB(args["labelColor"] as? Int)
    cornerRadius = (args["cornerRadius"] as? Double).map { CGFloat($0) }
    interactive = args["interactive"] as? Bool ?? true
    enabled = args["enabled"] as? Bool ?? true
    respectAccessibility = args["respectAccessibility"] as? Bool ?? true
  }

  func apply(args: [String: Any]) {
    title = args["title"] as? String ?? title
    leadingSymbol = args["leadingSymbol"] as? String
    trailingSymbol = args["trailingSymbol"] as? String
    tint = UIKitNativeColor.fromARGB(args["tint"] as? Int)
    labelColor = UIKitNativeColor.fromARGB(args["labelColor"] as? Int)
    cornerRadius = (args["cornerRadius"] as? Double).map { CGFloat($0) }
    interactive = args["interactive"] as? Bool ?? interactive
    enabled = args["enabled"] as? Bool ?? enabled
    respectAccessibility =
      args["respectAccessibility"] as? Bool ?? respectAccessibility
  }
}

// MARK: - SwiftUI

@available(iOS 16.0, *)
struct UIKitNativeButtonRoot: View {
  @ObservedObject var model: UIKitNativeButtonModel
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  private func shape() -> AnyShape {
    if let r = model.cornerRadius {
      return AnyShape(RoundedRectangle(cornerRadius: r, style: .continuous))
    }
    return AnyShape(Capsule())
  }

  private var label: some View {
    HStack(spacing: 6) {
      if let leading = model.leadingSymbol {
        Image(systemName: leading).font(.system(size: 16, weight: .semibold))
      }
      if !model.title.isEmpty {
        Text(model.title).font(.system(size: 17, weight: .semibold))
      }
      if let trailing = model.trailingSymbol {
        Image(systemName: trailing).font(.system(size: 16, weight: .semibold))
      }
    }
    .foregroundStyle(model.labelColor.map { Color(uiColor: $0) } ?? .primary)
    .padding(.horizontal, 20)
    .padding(.vertical, 12)
  }

  var body: some View {
    if #available(iOS 26.0, *) {
      GlassEffectContainer(spacing: 20) {
        Button(action: { model.onPressed?() }) {
          label
            .contentShape(shape())
            .glassEffect(resolvedGlass(), in: shape())
        }
        .buttonStyle(.plain)
        .disabled(!model.enabled)
        .opacity(model.enabled ? 1 : 0.4)
      }
    } else {
      Button(action: { model.onPressed?() }) { label }
        .buttonStyle(.borderedProminent)
        .tint(model.tint.map { Color(uiColor: $0) } ?? .accentColor)
        .clipShape(shape())
        .disabled(!model.enabled)
    }
  }

  @available(iOS 26.0, *)
  private func resolvedGlass() -> Glass {
    var glass = Glass.regular
    let interactive = UIKitNativeAccessibility.interactive(
      model.interactive,
      respect: model.respectAccessibility,
      reduceMotion: reduceMotion
    )
    if interactive { glass = glass.interactive() }
    if let tint = model.tint { glass = glass.tint(Color(uiColor: tint)) }
    return glass
  }
}
