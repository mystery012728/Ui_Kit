import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'ui_kit_macos_method_channel.dart';

abstract class UiKitMacosPlatform extends PlatformInterface {
  /// Constructs a UiKitMacosPlatform.
  UiKitMacosPlatform() : super(token: _token);

  static final Object _token = Object();

  static UiKitMacosPlatform _instance = MethodChannelUiKitMacos();

  /// The default instance of [UiKitMacosPlatform] to use.
  ///
  /// Defaults to [MethodChannelUiKitMacos].
  static UiKitMacosPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [UiKitMacosPlatform] when
  /// they register themselves.
  static set instance(UiKitMacosPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
