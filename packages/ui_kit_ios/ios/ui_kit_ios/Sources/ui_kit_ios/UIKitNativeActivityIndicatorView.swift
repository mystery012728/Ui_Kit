import Flutter
import SwiftUI
import UIKit

// MARK: - Factory

final class UIKitNativeActivityIndicatorViewFactory: NSObject, FlutterPlatformViewFactory {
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
    UIKitNativeActivityIndicatorPlatformView(
      frame: frame, viewId: viewId,
      args: args as? [String: Any] ?? [:], messenger: messenger)
  }
}

// MARK: - Platform view

final class UIKitNativeActivityIndicatorPlatformView: NSObject, FlutterPlatformView {
  private let container = UIView()
  private var host: UIViewController?

  init(frame: CGRect, viewId: Int64, args: [String: Any], messenger: FlutterBinaryMessenger) {
    let model = UIKitNativeActivityIndicatorModel(args: args)
    container.backgroundColor = .clear
    super.init()

    if #available(iOS 16.0, *) {
      let hosting = UIHostingController(rootView: UIKitNativeActivityIndicatorRoot(model: model))
      hosting.view.backgroundColor = .clear
      hosting.view.frame = container.bounds
      hosting.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      container.addSubview(hosting.view)
      host = hosting
    }
  }

  func view() -> UIView { container }
}

// MARK: - SwiftUI

final class UIKitNativeActivityIndicatorModel: ObservableObject {
  @Published var size: CGFloat
  @Published var tint: UIColor?

  init(args: [String: Any]) {
    size = (args["size"] as? Double).map { CGFloat($0) } ?? 24
    tint = UIKitNativeColor.fromARGB(args["tint"] as? Int)
  }
}

@available(iOS 16.0, *)
struct UIKitNativeActivityIndicatorRoot: View {
  @ObservedObject var model: UIKitNativeActivityIndicatorModel

  var body: some View {
    if #available(iOS 26.0, *) {
      ProgressView()
        .progressViewStyle(.circular)
        .scaleEffect(model.size / 24)
        .tint(model.tint.map { Color(uiColor: $0) })
    } else {
      ProgressView()
        .progressViewStyle(.circular)
        .scaleEffect(model.size / 24)
        .tint(model.tint.map { Color(uiColor: $0) })
    }
  }
}
