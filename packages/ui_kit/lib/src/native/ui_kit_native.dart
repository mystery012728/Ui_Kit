import 'package:mystery_ui_kit/src/platform_interface/ui_kit_platform_interface.dart';

/// Public facade over the native host bridge.
class UIKitNative {
  UIKitNative._();

  static UIKitNativePlatform get _platform => UIKitNativePlatform.instance;

  /// Whether a native host plugin responded.
  static Future<bool> isAvailable() => _platform.isAvailable();

  /// Host capability snapshot.
  static Future<UIKitNativeCapabilities> capabilities() =>
      _platform.getCapabilities();

  /// Shows a genuine native alert. Returns the selected action id.
  static Future<String?> showAlert({
    required String title,
    String? message,
    required List<UIKitNativeAction> actions,
  }) {
    return _platform.showAlert(
      title: title,
      message: message,
      actions: actions,
    );
  }

  /// Shows a genuine native action sheet. Returns the selected action id.
  static Future<String?> showActionSheet({
    String? title,
    String? message,
    required List<UIKitNativeAction> actions,
    UIKitNativeAction? cancelAction,
  }) {
    return _platform.showActionSheet(
      title: title,
      message: message,
      actions: actions,
      cancelAction: cancelAction,
    );
  }

  /// Presents the system share sheet.
  static Future<void> share({
    required String text,
    String? subject,
  }) {
    return _platform.share(text: text, subject: subject);
  }
}
