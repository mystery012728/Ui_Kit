import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native.dart';
import '../_internal/platform_utils.dart';
import 'ui_kit_liquid_glass.dart';

/// Glass / frosted surface with honest native vs Flutter labeling.
///
/// **Renderer:**
/// - iOS 26+ automatic/native: genuine `UIGlassEffect` Liquid Glass
/// - older iOS: `UIVisualEffectView` system material
/// - else: Flutter [BackdropFilter] blur (never labeled as Liquid Glass)
class UIKitGlass extends StatelessWidget {
  /// Creates a glass surface.
  const UIKitGlass({
    super.key,
    required this.child,
    this.sigma = 16,
    this.tint,
    this.borderRadius,
    this.padding,
    this.renderingMode,
    this.semanticLabel,
    this.preferNative = true,
    this.style = UIKitGlassStyle.regular,
  });

  /// Content above the frosted layer.
  final Widget child;

  /// Blur sigma for Flutter fallback.
  final double sigma;

  /// Tint color over the blur / glass.
  final Color? tint;

  /// Corner radius.
  final BorderRadius? borderRadius;

  /// Inner padding.
  final EdgeInsetsGeometry? padding;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// Accessibility label.
  final String? semanticLabel;

  /// Whether to attempt a native glass platform view.
  final bool preferNative;

  /// Liquid Glass style when available.
  final UIKitGlassStyle style;

  /// Whether this Dart widget itself is system Liquid Glass.
  /// Always false — Liquid Glass is an OS capability reported by the host.
  static const bool isSystemLiquidGlass = false;

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);
    final radius = borderRadius ?? BorderRadius.circular(16);
    final corner = radius.topLeft.x;

    return FutureBuilder<bool>(
      future: _shouldUseLiquidGlass(mode),
      builder: (context, snapshot) {
        final Widget surface;
        if (snapshot.data == true) {
          surface = UIKitLiquidGlassChrome(
            role: UIKitGlassRole.surface,
            style: style,
            interactive: false,
            cornerRadius: corner,
            tint: tint,
            padding: padding,
            renderingMode: mode,
            force: preferNative,
            child: child,
          );
        } else {
          surface = _flutterBlur(context, mode, radius);
        }

        if (semanticLabel == null) return surface;
        return Semantics(label: semanticLabel, child: surface);
      },
    );
  }

  Widget _flutterBlur(
    BuildContext context,
    UIKitRenderingMode mode,
    BorderRadius radius,
  ) {
    final fill = tint ??
        (uiKitUseCustom(mode)
            ? Colors.white.withValues(alpha: 0.18)
            : Theme.of(context).colorScheme.surface.withValues(alpha: 0.55));
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: radius,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
            ),
          ),
          child: padding == null
              ? child
              : Padding(padding: padding!, child: child),
        ),
      ),
    );
  }

  Future<bool> _shouldUseLiquidGlass(UIKitRenderingMode mode) async {
    if (!preferNative) return false;
    if (uiKitUseCustom(mode)) return false;
    if (kIsWeb) return false;
    if (defaultTargetPlatform != TargetPlatform.iOS) return false;
    final caps = await UIKitNative.capabilities();
    return caps.supports('liquidGlass') || caps.supports('systemMaterial');
  }
}

/// Thin wrapper around [UiKitView] / [AndroidView] for native chrome.
class UiKitNativeView extends StatelessWidget {
  /// Creates a native view host.
  const UiKitNativeView({
    super.key,
    required this.viewType,
    this.creationParams,
  });

  /// Registered platform view type.
  final String viewType;

  /// Optional creation params.
  final Map<String, dynamic>? creationParams;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const SizedBox.expand();
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return UiKitView(
          viewType: viewType,
          creationParams: creationParams,
          creationParamsCodec: const StandardMessageCodec(),
        );
      case TargetPlatform.android:
        return AndroidView(
          viewType: viewType,
          creationParams: creationParams,
          creationParamsCodec: const StandardMessageCodec(),
        );
      default:
        return const SizedBox.expand();
    }
  }
}
