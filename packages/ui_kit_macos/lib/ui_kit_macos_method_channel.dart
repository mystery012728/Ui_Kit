import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'ui_kit_macos_platform_interface.dart';

/// An implementation of [UiKitMacosPlatform] that uses method channels.
class MethodChannelUiKitMacos extends UiKitMacosPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('ui_kit_macos');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
