import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit_macos/ui_kit_macos.dart';
import 'package:ui_kit_macos/ui_kit_macos_platform_interface.dart';
import 'package:ui_kit_macos/ui_kit_macos_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockUiKitMacosPlatform
    with MockPlatformInterfaceMixin
    implements UiKitMacosPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final UiKitMacosPlatform initialPlatform = UiKitMacosPlatform.instance;

  test('$MethodChannelUiKitMacos is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelUiKitMacos>());
  });

  test('getPlatformVersion', () async {
    UiKitMacos uiKitMacosPlugin = UiKitMacos();
    MockUiKitMacosPlatform fakePlatform = MockUiKitMacosPlatform();
    UiKitMacosPlatform.instance = fakePlatform;

    expect(await uiKitMacosPlugin.getPlatformVersion(), '42');
  });
}
