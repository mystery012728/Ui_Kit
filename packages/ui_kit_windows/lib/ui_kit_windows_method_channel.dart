import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'ui_kit_windows_platform_interface.dart';

/// An implementation of [UiKitWindowsPlatform] that uses method channels.
class MethodChannelUiKitWindows extends UiKitWindowsPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('ui_kit_windows');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
