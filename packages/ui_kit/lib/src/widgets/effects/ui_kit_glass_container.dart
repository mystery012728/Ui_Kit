import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import 'ui_kit_glass.dart';

/// Glass surface sized to its [child], optionally tappable.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → SwiftUI
/// `glassEffect` surface (interactive glass morph when [onPressed] is set)
/// with Flutter [child] layered on top; otherwise [UIKitGlass].
class UIKitGlassContainer extends StatefulWidget {
  /// Creates a glass container.
  const UIKitGlassContainer({
    super.key,
    this.child,
    this.onPressed,
    this.tint,
    this.borderRadius = 20,
    this.padding,
    this.width,
    this.height,
    this.renderingMode,
    this.useLiquidGlass,
    this.semanticLabel,
  });

  /// Content above the glass.
  final Widget? child;

  /// Tap callback; makes the glass interactive.
  final VoidCallback? onPressed;

  /// Optional glass tint.
  final Color? tint;

  /// Corner radius.
  final double borderRadius;

  /// Inner padding around [child].
  final EdgeInsetsGeometry? padding;

  /// Fixed width (defaults to the child's / parent's).
  final double? width;

  /// Fixed height (defaults to the child's / parent's).
  final double? height;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  /// Accessibility label.
  final String? semanticLabel;

  @override
  State<UIKitGlassContainer> createState() => _UIKitGlassContainerState();
}

class _UIKitGlassContainerState extends State<UIKitGlassContainer>
    with UIKitPlatformViewMixin<UIKitGlassContainer> {
  @override
  String get nativeViewType => UIKitNativeViewTypes.container;

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'tint': uiKitColorToArgbOrNull(widget.tint),
    'cornerRadius': widget.borderRadius,
    'respectAccessibility': UIKitScope.of(context).respectAccessibilitySettings,
    'interactive': widget.onPressed != null,
  };

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    if (call.method == 'onPressed') widget.onPressed?.call();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    Widget content = widget.child ?? const SizedBox.expand();
    if (widget.padding != null) {
      content = Padding(padding: widget.padding!, child: content);
    }

    Widget result;
    if (uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    )) {
      final interactive = widget.onPressed != null;
      // No `updateConfig` on the native host: recreate it when config changes.
      final glass = KeyedSubtree(
        key: ValueKey<Object?>(
          Object.hash(widget.tint, widget.borderRadius, interactive),
        ),
        child: nativeGlassView(
          width: double.infinity,
          height: double.infinity,
          gesture: interactive
              ? UIKitNativeGesture.tap
              : UIKitNativeGesture.none,
        ),
      );
      result = Stack(
        children: [
          Positioned.fill(child: glass),
          // The native glass button underneath needs the taps for its morph.
          if (interactive) IgnorePointer(child: content) else content,
        ],
      );
    } else {
      result = UIKitGlass(
        tint: widget.tint,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        renderingMode: widget.renderingMode,
        child: content,
      );
      if (widget.onPressed != null) {
        result = GestureDetector(
          onTap: widget.onPressed,
          behavior: HitTestBehavior.opaque,
          child: result,
        );
      }
    }

    if (widget.width != null || widget.height != null) {
      result = SizedBox(
        width: widget.width,
        height: widget.height,
        child: result,
      );
    }
    if (widget.semanticLabel == null) return result;
    return Semantics(
      label: widget.semanticLabel,
      button: widget.onPressed != null,
      child: result,
    );
  }
}
