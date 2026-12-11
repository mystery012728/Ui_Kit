import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../engine/ui_kit_engine.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../effects/ui_kit_liquid_glass.dart';

/// Cross-platform switch with native / automatic / custom rendering modes.
///
/// On iOS automatic/native with Liquid Glass enabled, embeds a real SwiftUI
/// `Toggle` (Liquid Glass thumb on iOS 26+).
class UIKitSwitch extends StatefulWidget {
  /// Creates a switch.
  const UIKitSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.renderingMode,
    this.activeColor,
    this.semanticLabel,
    this.useLiquidGlass,
  });

  /// Whether the switch is on.
  final bool value;

  /// Change callback. Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Active track tint (also the native toggle tint).
  final Color? activeColor;

  /// Accessibility label.
  final String? semanticLabel;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  @override
  State<UIKitSwitch> createState() => _UIKitSwitchState();
}

class _UIKitSwitchState extends State<UIKitSwitch>
    with UIKitPlatformViewMixin<UIKitSwitch> {
  @override
  String get nativeViewType => UIKitNativeViewTypes.switchControl;

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'value': widget.value,
    'tint': uiKitColorToArgbOrNull(widget.activeColor),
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
  void didUpdateWidget(UIKitSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final config = UIKitScope.of(context);
    final mode = widget.renderingMode ?? config.renderingMode;
    UIKitEngine.resolveRenderer(mode: mode, nativeAvailable: false);

    final native = uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    );

    var child = native
        ? uiKitNativeEnabled(
            enabled: widget.onChanged != null,
            child: nativeGlassView(
              width: 52,
              height: 32,
              gesture: UIKitNativeGesture.eager,
            ),
          )
        : switch (mode) {
            UIKitRenderingMode.native ||
            UIKitRenderingMode.automatic => _buildAutomatic(context),
            UIKitRenderingMode.custom => _buildCustom(context),
          };

    if (widget.semanticLabel != null) {
      child = Semantics(
        toggled: widget.value,
        label: widget.semanticLabel,
        enabled: widget.onChanged != null,
        child: child,
      );
    }

    final wantGlass = widget.useLiquidGlass ?? true;
    if (native ||
        !wantGlass ||
        mode == UIKitRenderingMode.custom ||
        Theme.of(context).platform != TargetPlatform.iOS) {
      return child;
    }

    return UIKitLiquidGlassChrome(
      role: UIKitGlassRole.control,
      interactive: true,
      cornerRadius: 100,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      renderingMode: mode,
      child: child,
    );
  }

  Widget _buildAutomatic(BuildContext context) {
    final platform = Theme.of(context).platform;
    final isCupertino =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

    if (isCupertino) {
      return CupertinoSwitch(
        value: widget.value,
        onChanged: widget.onChanged,
        activeTrackColor: widget.activeColor,
      );
    }

    return Switch(
      value: widget.value,
      onChanged: widget.onChanged,
      activeThumbColor: widget.activeColor,
    );
  }

  Widget _buildCustom(BuildContext context) {
    return Switch(
      value: widget.value,
      onChanged: widget.onChanged,
      activeThumbColor: widget.activeColor,
    );
  }
}
