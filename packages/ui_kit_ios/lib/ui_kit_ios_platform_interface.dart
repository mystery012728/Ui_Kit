import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'ui_kit_ios_method_channel.dart';

abstract class UiKitIosPlatform extends PlatformInterface {
  /// Constructs a UiKitIosPlatform.
  UiKitIosPlatform() : super(token: _token);

  static final Object _token = Object();

  static UiKitIosPlatform _instance = MethodChannelUiKitIos();

  /// The default instance of [UiKitIosPlatform] to use.
  ///
  /// Defaults to [MethodChannelUiKitIos].
  static UiKitIosPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [UiKitIosPlatform] when
  /// they register themselves.
  static set instance(UiKitIosPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
