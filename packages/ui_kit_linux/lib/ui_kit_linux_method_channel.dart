import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'ui_kit_linux_platform_interface.dart';

/// An implementation of [UiKitLinuxPlatform] that uses method channels.
class MethodChannelUiKitLinux extends UiKitLinuxPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('ui_kit_linux');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
