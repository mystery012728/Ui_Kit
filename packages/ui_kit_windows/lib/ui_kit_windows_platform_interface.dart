import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'ui_kit_windows_method_channel.dart';

abstract class UiKitWindowsPlatform extends PlatformInterface {
  /// Constructs a UiKitWindowsPlatform.
  UiKitWindowsPlatform() : super(token: _token);

  static final Object _token = Object();

  static UiKitWindowsPlatform _instance = MethodChannelUiKitWindows();

  /// The default instance of [UiKitWindowsPlatform] to use.
  ///
  /// Defaults to [MethodChannelUiKitWindows].
  static UiKitWindowsPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [UiKitWindowsPlatform] when
  /// they register themselves.
  static set instance(UiKitWindowsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
