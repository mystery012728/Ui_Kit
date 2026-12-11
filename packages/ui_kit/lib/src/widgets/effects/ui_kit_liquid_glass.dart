import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native.dart';
import '../_internal/platform_utils.dart';

/// Liquid Glass visual style (maps to `UIGlassEffect.Style` on iOS 26+).
enum UIKitGlassStyle {
  /// Standard Liquid Glass.
  regular,

  /// Clearer glass.
  clear,
}

/// Role hint for native glass platform views.
enum UIKitGlassRole {
  /// Generic surface / card.
  surface,

  /// Button capsule.
  button,

  /// Control chrome (switch/segment surrounds).
  control,

  /// Navigation / tab bar strip.
  bar,

  /// Slider track surround.
  slider,
}

/// Whether Liquid Glass chrome should wrap interactive widgets on this device.
class UIKitLiquidGlass {
  UIKitLiquidGlass._();

  static Future<bool>? _cached;

  /// Clears the capability cache (tests / hot restart).
  static void clearCache() => _cached = null;

  /// True when iOS host reports real Liquid Glass support.
  static Future<bool> isAvailable() {
    return _cached ??= () async {
      if (kIsWeb) return false;
      if (defaultTargetPlatform != TargetPlatform.iOS) return false;
      final caps = await UIKitNative.capabilities();
      return caps.supports('liquidGlass');
    }();
  }

  /// Whether [mode] + config should auto-apply glass on iOS.
  static bool shouldApply(BuildContext context, UIKitRenderingMode mode) {
    if (!UIKitScope.of(context).enableLiquidGlass) return false;
    return mode == UIKitRenderingMode.automatic ||
        mode == UIKitRenderingMode.native;
  }
}

int _colorToArgb(Color color) {
  final a = (color.a * 255.0).round() & 0xff;
  final r = (color.r * 255.0).round() & 0xff;
  final g = (color.g * 255.0).round() & 0xff;
  final b = (color.b * 255.0).round() & 0xff;
  return (a << 24) | (r << 16) | (g << 8) | b;
}

/// Native Liquid Glass backdrop (iOS 26+ `UIGlassEffect`) with Flutter child.
///
/// On unsupported platforms / custom mode, falls back to translucent surface.
class UIKitLiquidGlassChrome extends StatelessWidget {
  /// Creates glass chrome around [child].
  const UIKitLiquidGlassChrome({
    super.key,
    required this.child,
    this.role = UIKitGlassRole.surface,
    this.style = UIKitGlassStyle.regular,
    this.interactive,
    this.cornerRadius,
    this.tint,
    this.height,
    this.width,
    this.padding,
    this.renderingMode,
    this.force = false,
  });

  /// Foreground content.
  final Widget child;

  /// Native glass role.
  final UIKitGlassRole role;

  /// Glass style.
  final UIKitGlassStyle style;

  /// Interactive bounce (buttons/controls).
  final bool? interactive;

  /// Corner radius (large ≈ capsule).
  final double? cornerRadius;

  /// Optional tint.
  final Color? tint;

  /// Fixed height.
  final double? height;

  /// Fixed width.
  final double? width;

  /// Inner padding.
  final EdgeInsetsGeometry? padding;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// Force glass attempt even in custom mode.
  final bool force;

  static String _viewType(UIKitGlassRole role) {
    switch (role) {
      case UIKitGlassRole.button:
        return 'com.uikit.native/glass_button';
      case UIKitGlassRole.control:
        return 'com.uikit.native/glass_control';
      case UIKitGlassRole.bar:
        return 'com.uikit.native/glass_bar';
      case UIKitGlassRole.slider:
        return 'com.uikit.native/glass_slider';
      case UIKitGlassRole.surface:
        return 'com.uikit.native/glass';
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);

    return FutureBuilder<bool>(
      future: UIKitLiquidGlass.isAvailable(),
      builder: (context, snapshot) {
        final available = snapshot.data == true;
        final apply = available &&
            (force || UIKitLiquidGlass.shouldApply(context, mode));

        if (!apply || defaultTargetPlatform != TargetPlatform.iOS) {
          return _fallback(context);
        }

        final params = <String, dynamic>{
          'role': role.name,
          'style': style.name,
          'interactive': interactive ??
              (role == UIKitGlassRole.button ||
                  role == UIKitGlassRole.control ||
                  role == UIKitGlassRole.slider),
          if (cornerRadius != null) 'cornerRadius': cornerRadius,
          if (tint != null) 'tint': _colorToArgb(tint!),
        };

        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: UiKitView(
                  viewType: _viewType(role),
                  creationParams: params,
                  creationParamsCodec: const StandardMessageCodec(),
                ),
              ),
              if (padding != null)
                Padding(padding: padding!, child: child)
              else
                child,
            ],
          ),
        );
      },
    );
  }

  Widget _fallback(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(
          cornerRadius != null && cornerRadius! >= 99
              ? 999
              : (cornerRadius ?? 16),
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
        ),
      ),
      child: child,
    );
  }
}

/// Bottom / navigation bar Liquid Glass strip for iOS.
class UIKitGlassBarBackground extends StatelessWidget {
  /// Creates a glass bar background behind [child].
  const UIKitGlassBarBackground({
    super.key,
    required this.child,
    this.height,
    this.renderingMode,
  });

  /// Bar content.
  final Widget child;

  /// Optional height.
  final double? height;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    return UIKitLiquidGlassChrome(
      role: UIKitGlassRole.bar,
      style: UIKitGlassStyle.regular,
      interactive: false,
      cornerRadius: 0,
      height: height,
      renderingMode: renderingMode,
      child: child,
    );
  }
}
