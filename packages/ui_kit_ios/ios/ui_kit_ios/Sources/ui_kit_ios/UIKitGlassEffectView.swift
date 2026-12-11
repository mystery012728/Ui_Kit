import Flutter
import UIKit

/// Native Liquid Glass / system-material platform views for UI_KIT.
///
/// On iOS 26+: uses genuine `UIGlassEffect` (Liquid Glass).
/// On earlier OS: falls back to `UIBlurEffect.systemMaterial` (not Liquid Glass).
@objc public class UIKitGlassEffectViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  @objc public init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  public func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return UIKitGlassEffectView(frame: frame, arguments: args as? [String: Any])
  }

  public func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }
}

final class UIKitGlassEffectView: NSObject, FlutterPlatformView {
  private let container: UIView
  private let effectView: UIVisualEffectView

  init(frame: CGRect, arguments args: [String: Any]?) {
    container = UIView(frame: frame)
    container.backgroundColor = .clear
    container.clipsToBounds = true
    effectView = UIVisualEffectView(effect: nil)
    effectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    super.init()

    let role = (args?["role"] as? String) ?? "surface"
    let styleName = (args?["style"] as? String) ?? "regular"
    let interactive = (args?["interactive"] as? Bool)
      ?? (role == "button" || role == "control" || role == "slider")
    let cornerRadius = CGFloat(args?["cornerRadius"] as? Double ?? defaultRadius(for: role))
    let tintARGB = args?["tint"] as? Int

    effectView.frame = container.bounds
    container.addSubview(effectView)

    applyGlass(
      styleName: styleName,
      interactive: interactive,
      cornerRadius: cornerRadius,
      tintARGB: tintARGB,
      role: role
    )
  }

  func view() -> UIView { container }

  private func defaultRadius(for role: String) -> Double {
    switch role {
    case "button", "control": return 100
    case "bar": return 0
    case "slider": return 18
    default: return 22
    }
  }

  private func applyGlass(
    styleName: String,
    interactive: Bool,
    cornerRadius: CGFloat,
    tintARGB: Int?,
    role: String
  ) {
    if #available(iOS 26.0, *) {
      let glass: UIGlassEffect
      if styleName == "clear" {
        glass = UIGlassEffect(style: .clear)
      } else {
        glass = UIGlassEffect(style: .regular)
      }
      glass.isInteractive = interactive
      if let tintARGB {
        glass.tintColor = color(fromARGB: tintARGB)
      }
      effectView.effect = glass
      effectView.accessibilityLabel = "UIKit Liquid Glass (\(role)/\(styleName))"
      applyCornerRadius(cornerRadius)
      return
    }

    if #available(iOS 13.0, *) {
      effectView.effect = UIBlurEffect(style: .systemMaterial)
      effectView.accessibilityLabel = "UIKit system material (\(role))"
    } else {
      effectView.effect = UIBlurEffect(style: .light)
      effectView.accessibilityLabel = "UIKit blur material (\(role))"
    }
    applyCornerRadius(cornerRadius)
  }

  private func applyCornerRadius(_ radius: CGFloat) {
    if radius <= 0 {
      container.layer.cornerRadius = 0
      effectView.layer.cornerRadius = 0
      return
    }
    // Large radius ≈ capsule.
    let resolved = radius >= 99 ? 1000 : radius
    container.layer.cornerRadius = resolved
    container.clipsToBounds = true
    effectView.layer.cornerRadius = resolved
    effectView.clipsToBounds = true
  }

  private func color(fromARGB value: Int) -> UIColor {
    let a = CGFloat((value >> 24) & 0xFF) / 255.0
    let r = CGFloat((value >> 16) & 0xFF) / 255.0
    let g = CGFloat((value >> 8) & 0xFF) / 255.0
    let b = CGFloat(value & 0xFF) / 255.0
    return UIColor(red: r, green: g, blue: b, alpha: a)
  }
}
