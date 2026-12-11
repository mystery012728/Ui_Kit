import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'ui_kit_android_platform_interface.dart';

/// An implementation of [UiKitAndroidPlatform] that uses method channels.
class MethodChannelUiKitAndroid extends UiKitAndroidPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('ui_kit_android');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
