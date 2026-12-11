import 'package:flutter/services.dart';

import 'ui_kit_native_view_types.dart';
import 'ui_kit_platform_view.dart';

/// One selectable button in [UIKitNativePresenter.presentAlert].
class UIKitAlertButton {
  /// Creates an alert button.
  const UIKitAlertButton({
    required this.id,
    required this.label,
    this.destructive = false,
  });

  /// Identifier returned when this button is tapped.
  final String id;

  /// Visible button text.
  final String label;

  /// Whether the button is styled as destructive (red on iOS).
  final bool destructive;

  Map<String, Object> _toMap() => <String, Object>{
    'id': id,
    'label': label,
    'destructive': destructive,
  };
}

/// Low-level bridge to the native iOS presenter that drives SwiftUI sheets,
/// alerts and popovers over `com.uikit.native/presenter`.
///
/// Native sheets/popovers render native content only (a title + dismiss);
/// use [UIKitSheet.show] / [UIKitPopover] for arbitrary Flutter children.
/// Every method is a no-op (returns `false` / `null`) off iOS or when the
/// host plugin isn't registered.
class UIKitNativePresenter {
  UIKitNativePresenter._();

  static const MethodChannel _channel = MethodChannel(
    UIKitNativeViewTypes.presenterChannel,
  );

  /// Presents a native page sheet. Completes when it is dismissed.
  ///
  /// Returns `false` when the native presenter is unavailable.
  static Future<bool> presentSheet({String title = ''}) {
    return _present('presentSheet', <String, Object>{'title': title});
  }

  /// Presents a native popover anchored to the root view.
  ///
  /// Returns `false` when the native presenter is unavailable.
  static Future<bool> presentPopover({String title = ''}) {
    return _present('presentPopover', <String, Object>{'title': title});
  }

  /// Presents a native alert. Returns the tapped [UIKitAlertButton.id], or
  /// `null` when unavailable.
  static Future<String?> presentAlert({
    required String title,
    String message = '',
    List<UIKitAlertButton> buttons = const <UIKitAlertButton>[],
  }) async {
    if (!uiKitIsNativeGlassPlatform) return null;
    try {
      return await _channel
          .invokeMethod<String>('presentAlert', <String, Object>{
            'title': title,
            'message': message,
            'buttons': buttons.map((b) => b._toMap()).toList(growable: false),
          });
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<bool> _present(String method, Map<String, Object> args) async {
    if (!uiKitIsNativeGlassPlatform) return false;
    try {
      await _channel.invokeMethod<void>(method, args);
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
