import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'ui_kit_native_action.dart';
import 'ui_kit_native_capabilities.dart';
import 'ui_kit_native_platform.dart';

/// Default [UIKitNativePlatform] over [MethodChannel].
class MethodChannelUIKitNative extends UIKitNativePlatform {
  /// Creates a method-channel backend.
  MethodChannelUIKitNative({
    MethodChannel? channel,
  }) : _channel = channel ??
            const MethodChannel(UIKitNativePlatform.channelName);

  final MethodChannel _channel;

  @override
  Future<bool> isAvailable() async {
    try {
      final value = await _channel.invokeMethod<bool>('isAvailable');
      return value ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<UIKitNativeCapabilities> getCapabilities() async {
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
        'getCapabilities',
      );
      if (raw == null) return UIKitNativeCapabilities.unavailable;
      return UIKitNativeCapabilities.fromMap(raw);
    } on MissingPluginException {
      return UIKitNativeCapabilities.unavailable;
    } on PlatformException catch (error, stack) {
      debugPrint('UIKitNative getCapabilities failed: $error\n$stack');
      return UIKitNativeCapabilities.unavailable;
    }
  }

  @override
  Future<String?> showAlert({
    required String title,
    String? message,
    required List<UIKitNativeAction> actions,
  }) {
    return _channel.invokeMethod<String>('showAlert', <String, Object?>{
      'title': title,
      'message': message,
      'actions': actions.map((a) => a.toMap()).toList(growable: false),
    });
  }

  @override
  Future<String?> showActionSheet({
    String? title,
    String? message,
    required List<UIKitNativeAction> actions,
    UIKitNativeAction? cancelAction,
  }) {
    return _channel.invokeMethod<String>('showActionSheet', <String, Object?>{
      'title': title,
      'message': message,
      'actions': actions.map((a) => a.toMap()).toList(growable: false),
      'cancelAction': cancelAction?.toMap(),
    });
  }

  @override
  Future<void> share({
    required String text,
    String? subject,
  }) {
    return _channel.invokeMethod<void>('share', <String, Object?>{
      'text': text,
      'subject': subject,
    });
  }
}
