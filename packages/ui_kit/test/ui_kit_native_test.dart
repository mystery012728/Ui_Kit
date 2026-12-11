import 'package:flutter_test/flutter_test.dart';
import 'package:mystery_ui_kit/ui_kit.dart';
import 'package:mystery_ui_kit/src/platform_interface/ui_kit_platform_interface.dart';

class _FakeNative extends UIKitNativePlatform {
  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<UIKitNativeCapabilities> getCapabilities() async {
    return const UIKitNativeCapabilities(
      platform: 'ios',
      osVersion: '26.0',
      apiVersion: 1,
      features: {
        'alert': true,
        'actionSheet': true,
        'share': true,
        'liquidGlass': true,
      },
      nativeComponents: ['UIKitDialog', 'UIKitActionSheet', 'UIKitShareSheet'],
    );
  }

  @override
  Future<String?> showAlert({
    required String title,
    String? message,
    required List<UIKitNativeAction> actions,
  }) async {
    return actions.isEmpty ? null : actions.first.id;
  }

  @override
  Future<String?> showActionSheet({
    String? title,
    String? message,
    required List<UIKitNativeAction> actions,
    UIKitNativeAction? cancelAction,
  }) async {
    return actions.isEmpty ? null : actions.first.id;
  }

  @override
  Future<void> share({required String text, String? subject}) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    UIKitNativePlatform.instance = MethodChannelUIKitNative();
  });

  test('inspect merges fake native capabilities', () async {
    UIKitNativePlatform.instance = _FakeNative();
    final report = await UIKit.inspect();
    expect(report.platform, 'ios');
    expect(report.capabilities['liquidGlass'], isTrue);
    expect(report.nativeRenderers, contains('UIKitDialog'));
    expect(report.capabilities['nativeHost'], isTrue);
  });

  test('UIKitNative showAlert returns selected id', () async {
    UIKitNativePlatform.instance = _FakeNative();
    final id = await UIKitNative.showAlert(
      title: 'Hi',
      actions: const [
        UIKitNativeAction(id: 'ok', title: 'OK'),
      ],
    );
    expect(id, 'ok');
  });

  test('engine prefers native renderer when available', () {
    final renderer = UIKitEngine.resolveRenderer(
      mode: UIKitRenderingMode.automatic,
      nativeAvailable: true,
    );
    expect(renderer, UIKitRenderer.native);
  });
}
