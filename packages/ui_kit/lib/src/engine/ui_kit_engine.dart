import 'package:flutter/foundation.dart';

import '../capabilities/ui_kit_capability_report.dart';
import '../config/ui_kit_config.dart';
import '../config/ui_kit_rendering_mode.dart';
import '../native/ui_kit_native.dart';
import '../renderer/ui_kit_renderer.dart';

/// Core engine: platform detection, mode resolution, capability reporting.
class UIKitEngine {
  UIKitEngine._();

  static UIKitConfig _config = const UIKitConfig();

  /// Active global config (mirrors app-level defaults).
  static UIKitConfig get config => _config;

  /// Updates the engine configuration.
  static void configure(UIKitConfig config) {
    _config = config;
  }

  /// Resolves the effective renderer for a component request.
  static UIKitRenderer resolveRenderer({
    UIKitRenderingMode? mode,
    required bool nativeAvailable,
  }) {
    final effective = mode ?? _config.renderingMode;
    switch (effective) {
      case UIKitRenderingMode.native:
        return nativeAvailable
            ? UIKitRenderer.native
            : UIKitRenderer.fallback;
      case UIKitRenderingMode.automatic:
        return nativeAvailable
            ? UIKitRenderer.native
            : UIKitRenderer.adaptiveFlutter;
      case UIKitRenderingMode.custom:
        return UIKitRenderer.customFlutter;
    }
  }

  /// Inspects current platform capabilities (merges Dart + native host).
  static Future<UIKitCapabilityReport> inspect() async {
    final platform = _detectPlatform();
    final host = await UIKitNative.capabilities();
    final hostAvailable = host.platform != 'none' && host.apiVersion > 0;

    final capabilities = <String, bool>{
      'animations': _config.enableAnimations,
      'haptics': _config.enableHaptics,
      'accessibility': _config.respectAccessibilitySettings,
      'nativeHost': hostAvailable,
      ...host.features,
    };

    final nativeRenderers = hostAvailable
        ? host.nativeComponents
        : const <String>[];

    final fallbackRenderers = <String>[
      'UIKitButton',
      'UIKitTextField',
      'UIKitScaffold',
      'UIKitNavigationBar',
      'UIKitTabView',
      'UIKitSlider',
      'UIKitSwitch',
      'UIKitCheckbox',
      'UIKitList',
      'UIKitScrollView',
      if (!host.supports('liquidGlass')) 'UIKitGlass (Flutter blur fallback)',
      if (!hostAvailable) 'UIKitDialog (adaptive Flutter fallback)',
      if (!hostAvailable) 'UIKitActionSheet (adaptive Flutter fallback)',
      if (!hostAvailable) 'UIKitShareSheet (unavailable)',
    ];

    return UIKitCapabilityReport(
      platform: hostAvailable ? host.platform : platform,
      osVersion: hostAvailable ? host.osVersion : 'unknown',
      capabilities: capabilities,
      nativeRenderers: nativeRenderers,
      fallbackRenderers: fallbackRenderers,
    );
  }

  /// Whether [componentId] currently has a genuine native renderer.
  static Future<bool> hasNativeRenderer(String componentId) async {
    final report = await inspect();
    return report.nativeRenderers.contains(componentId);
  }

  static String _detectPlatform() {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.macOS:
        return 'macos';
      case TargetPlatform.windows:
        return 'windows';
      case TargetPlatform.linux:
        return 'linux';
      case TargetPlatform.fuchsia:
        return 'fuchsia';
    }
  }
}

/// Public entry for capability inspection.
class UIKit {
  UIKit._();

  /// Returns a capability report for the current environment.
  static Future<UIKitCapabilityReport> inspect() => UIKitEngine.inspect();

  /// Whether a native host is registered and responding.
  static Future<bool> nativeAvailable() => UIKitNative.isAvailable();
}
