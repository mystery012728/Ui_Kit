import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit_ios/ui_kit_ios.dart';
import 'package:ui_kit_ios/ui_kit_ios_platform_interface.dart';
import 'package:ui_kit_ios/ui_kit_ios_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockUiKitIosPlatform
    with MockPlatformInterfaceMixin
    implements UiKitIosPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final UiKitIosPlatform initialPlatform = UiKitIosPlatform.instance;

  test('$MethodChannelUiKitIos is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelUiKitIos>());
  });

  test('getPlatformVersion', () async {
    UiKitIos uiKitIosPlugin = UiKitIos();
    MockUiKitIosPlatform fakePlatform = MockUiKitIosPlatform();
    UiKitIosPlatform.instance = fakePlatform;

    expect(await uiKitIosPlugin.getPlatformVersion(), '42');
  });
}
