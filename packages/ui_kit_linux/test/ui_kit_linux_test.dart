import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit_linux/ui_kit_linux.dart';
import 'package:ui_kit_linux/ui_kit_linux_platform_interface.dart';
import 'package:ui_kit_linux/ui_kit_linux_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockUiKitLinuxPlatform
    with MockPlatformInterfaceMixin
    implements UiKitLinuxPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final UiKitLinuxPlatform initialPlatform = UiKitLinuxPlatform.instance;

  test('$MethodChannelUiKitLinux is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelUiKitLinux>());
  });

  test('getPlatformVersion', () async {
    UiKitLinux uiKitLinuxPlugin = UiKitLinux();
    MockUiKitLinuxPlatform fakePlatform = MockUiKitLinuxPlatform();
    UiKitLinuxPlatform.instance = fakePlatform;

    expect(await uiKitLinuxPlugin.getPlatformVersion(), '42');
  });
}
