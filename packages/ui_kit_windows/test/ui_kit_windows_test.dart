import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit_windows/ui_kit_windows.dart';
import 'package:ui_kit_windows/ui_kit_windows_platform_interface.dart';
import 'package:ui_kit_windows/ui_kit_windows_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockUiKitWindowsPlatform
    with MockPlatformInterfaceMixin
    implements UiKitWindowsPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final UiKitWindowsPlatform initialPlatform = UiKitWindowsPlatform.instance;

  test('$MethodChannelUiKitWindows is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelUiKitWindows>());
  });

  test('getPlatformVersion', () async {
    UiKitWindows uiKitWindowsPlugin = UiKitWindows();
    MockUiKitWindowsPlatform fakePlatform = MockUiKitWindowsPlatform();
    UiKitWindowsPlatform.instance = fakePlatform;

    expect(await uiKitWindowsPlugin.getPlatformVersion(), '42');
  });
}
