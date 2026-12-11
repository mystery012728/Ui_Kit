import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'ui_kit_linux_method_channel.dart';

abstract class UiKitLinuxPlatform extends PlatformInterface {
  /// Constructs a UiKitLinuxPlatform.
  UiKitLinuxPlatform() : super(token: _token);

  static final Object _token = Object();

  static UiKitLinuxPlatform _instance = MethodChannelUiKitLinux();

  /// The default instance of [UiKitLinuxPlatform] to use.
  ///
  /// Defaults to [MethodChannelUiKitLinux].
  static UiKitLinuxPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [UiKitLinuxPlatform] when
  /// they register themselves.
  static set instance(UiKitLinuxPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
