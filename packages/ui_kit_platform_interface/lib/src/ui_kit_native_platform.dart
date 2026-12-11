import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'method_channel_ui_kit_native.dart';
import 'ui_kit_native_action.dart';
import 'ui_kit_native_capabilities.dart';

/// Contract implemented by iOS / Android / desktop native hosts.
abstract class UIKitNativePlatform extends PlatformInterface {
  /// Creates a platform instance.
  UIKitNativePlatform() : super(token: _token);

  static final Object _token = Object();

  static UIKitNativePlatform _instance = MethodChannelUIKitNative();

  /// The default instance — method channel until a host registers.
  static UIKitNativePlatform get instance => _instance;

  /// Sets the platform instance (used by federated plugins / tests).
  static set instance(UIKitNativePlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Shared channel name across hosts.
  static const String channelName = 'com.uikit.native';

  /// Current host API version expected by Dart.
  static const int expectedApiVersion = 1;

  /// Returns whether a native host responded.
  Future<bool> isAvailable() {
    throw UnimplementedError('isAvailable() has not been implemented.');
  }

  /// Fetches host capabilities.
  Future<UIKitNativeCapabilities> getCapabilities() {
    throw UnimplementedError('getCapabilities() has not been implemented.');
  }

  /// Shows a native alert. Returns selected action id, or null if dismissed.
  Future<String?> showAlert({
    required String title,
    String? message,
    required List<UIKitNativeAction> actions,
  }) {
    throw UnimplementedError('showAlert() has not been implemented.');
  }

  /// Shows a native action sheet. Returns selected action id, or null.
  Future<String?> showActionSheet({
    String? title,
    String? message,
    required List<UIKitNativeAction> actions,
    UIKitNativeAction? cancelAction,
  }) {
    throw UnimplementedError('showActionSheet() has not been implemented.');
  }

  /// Presents the system share sheet.
  Future<void> share({
    required String text,
    String? subject,
  }) {
    throw UnimplementedError('share() has not been implemented.');
  }
}
