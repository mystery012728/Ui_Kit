// Pigeon contract (source of truth for typed native bridge).
// Generate with: dart run pigeon --input pigeons/ui_kit_native_api.dart
// Current runtime uses MethodChannelUIKitNative with the same method names
// so hosts stay compatible while codegen is optional.

import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'packages/ui_kit_platform_interface/lib/src/pigeon/ui_kit_native_api.g.dart',
    swiftOut: 'packages/ui_kit_ios/ios/ui_kit_ios/Sources/ui_kit_ios/UIKitNativeApi.g.swift',
    kotlinOut:
        'packages/ui_kit_android/android/src/main/kotlin/com/uikit/ui_kit_android/UIKitNativeApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.uikit.ui_kit_android'),
    copyrightHeader: 'pigeons/copyright.txt',
  ),
)
class NativeActionMessage {
  NativeActionMessage({
    required this.id,
    required this.title,
    required this.role,
  });

  String id;
  String title;
  String role;
}

class NativeCapabilitiesMessage {
  NativeCapabilitiesMessage({
    required this.platform,
    required this.osVersion,
    required this.apiVersion,
    required this.features,
    required this.nativeComponents,
  });

  String platform;
  String osVersion;
  int apiVersion;
  Map<String, bool> features;
  List<String> nativeComponents;
}

@HostApi()
abstract class UIKitNativeHostApi {
  bool isAvailable();

  NativeCapabilitiesMessage getCapabilities();

  String? showAlert(
    String title,
    String? message,
    List<NativeActionMessage> actions,
  );

  String? showActionSheet(
    String? title,
    String? message,
    List<NativeActionMessage> actions,
    NativeActionMessage? cancelAction,
  );

  void share(String text, String? subject);
}
