import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'ui_kit_android_method_channel.dart';

abstract class UiKitAndroidPlatform extends PlatformInterface {
  /// Constructs a UiKitAndroidPlatform.
  UiKitAndroidPlatform() : super(token: _token);

  static final Object _token = Object();

  static UiKitAndroidPlatform _instance = MethodChannelUiKitAndroid();

  /// The default instance of [UiKitAndroidPlatform] to use.
  ///
  /// Defaults to [MethodChannelUiKitAndroid].
  static UiKitAndroidPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [UiKitAndroidPlatform] when
  /// they register themselves.
  static set instance(UiKitAndroidPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
