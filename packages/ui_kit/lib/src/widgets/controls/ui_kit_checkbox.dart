import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../engine/ui_kit_engine.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';

/// Cross-platform checkbox with native / automatic / custom rendering modes.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → SwiftUI glass
/// checkbox (bool only; [tristate] or a null [value] falls back to Flutter);
/// automatic → CupertinoCheckbox / Checkbox; custom → Checkbox.
class UIKitCheckbox extends StatefulWidget {
  /// Creates a checkbox.
  const UIKitCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.renderingMode,
    this.activeColor,
    this.semanticLabel,
    this.useLiquidGlass,
    this.size = 28,
  });

  /// Whether the checkbox is checked. Null when [tristate] is true.
  final bool? value;

  /// Change callback. Null disables the checkbox.
  final ValueChanged<bool?>? onChanged;

  /// Whether null is a valid value (indeterminate).
  final bool tristate;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Active fill color (also the native glass tint).
  final Color? activeColor;

  /// Accessibility label.
  final String? semanticLabel;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  /// Side length of the native control.
  final double size;

  @override
  State<UIKitCheckbox> createState() => _UIKitCheckboxState();
}

class _UIKitCheckboxState extends State<UIKitCheckbox>
    with UIKitPlatformViewMixin<UIKitCheckbox> {
  @override
  String get nativeViewType => UIKitNativeViewTypes.checkbox;

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'value': widget.value ?? false,
    'tint': uiKitColorToArgbOrNull(widget.activeColor),
    'respectAccessibility': UIKitScope.of(context).respectAccessibilitySettings,
  };

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    if (call.method == 'onChanged' && call.arguments is bool) {
      widget.onChanged?.call(call.arguments as bool);
      reconcileNativeValue();
    }
    return null;
  }

  @override
  void didUpdateWidget(UIKitCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final config = UIKitScope.of(context);
    final mode = widget.renderingMode ?? config.renderingMode;
    UIKitEngine.resolveRenderer(mode: mode, nativeAvailable: false);

    final native =
        !widget.tristate &&
        widget.value != null &&
        uiKitShouldUseNativeGlassControl(
          context,
          renderingMode: widget.renderingMode,
          useLiquidGlass: widget.useLiquidGlass,
        );

    final child = native
        ? uiKitNativeEnabled(
            enabled: widget.onChanged != null,
            child: nativeGlassView(width: widget.size, height: widget.size),
          )
        : switch (mode) {
            UIKitRenderingMode.native ||
            UIKitRenderingMode.automatic => _buildAutomatic(context),
            UIKitRenderingMode.custom => _buildCustom(context),
          };

    if (widget.semanticLabel == null) return child;
    return Semantics(
      checked: widget.value == true,
      label: widget.semanticLabel,
      enabled: widget.onChanged != null,
      child: child,
    );
  }

  Widget _buildAutomatic(BuildContext context) {
    final platform = Theme.of(context).platform;
    final isCupertino =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

    if (isCupertino) {
      return CupertinoCheckbox(
        value: widget.value,
        tristate: widget.tristate,
        onChanged: widget.onChanged,
        activeColor: widget.activeColor,
      );
    }

    return Checkbox(
      value: widget.value,
      tristate: widget.tristate,
      onChanged: widget.onChanged,
      activeColor: widget.activeColor,
    );
  }

  Widget _buildCustom(BuildContext context) {
    return Checkbox(
      value: widget.value,
      tristate: widget.tristate,
      onChanged: widget.onChanged,
      activeColor: widget.activeColor,
    );
  }
}
