import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit_android/ui_kit_android.dart';
import 'package:ui_kit_android/ui_kit_android_platform_interface.dart';
import 'package:ui_kit_android/ui_kit_android_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockUiKitAndroidPlatform
    with MockPlatformInterfaceMixin
    implements UiKitAndroidPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final UiKitAndroidPlatform initialPlatform = UiKitAndroidPlatform.instance;

  test('$MethodChannelUiKitAndroid is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelUiKitAndroid>());
  });

  test('getPlatformVersion', () async {
    UiKitAndroid uiKitAndroidPlugin = UiKitAndroid();
    MockUiKitAndroidPlatform fakePlatform = MockUiKitAndroidPlatform();
    UiKitAndroidPlatform.instance = fakePlatform;

    expect(await uiKitAndroidPlugin.getPlatformVersion(), '42');
  });
}
