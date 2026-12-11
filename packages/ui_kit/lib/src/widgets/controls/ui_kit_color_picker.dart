import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/platform_utils.dart';

/// Color well that opens a color chooser.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → SwiftUI
/// `ColorPicker` (full system color sheet); otherwise a swatch that opens a
/// grid of [swatches] in a Cupertino popup / Material bottom sheet.
class UIKitColorPicker extends StatefulWidget {
  /// Creates a color picker.
  const UIKitColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.swatches,
    this.size = 32,
    this.renderingMode,
    this.useLiquidGlass,
    this.semanticLabel,
  });

  /// Selected color.
  final Color value;

  /// Change callback. Null disables the picker.
  final ValueChanged<Color>? onChanged;

  /// Choices for the Flutter fallback (defaults to the iOS system palette).
  final List<Color>? swatches;

  /// Fallback swatch diameter.
  final double size;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  /// Accessibility label.
  final String? semanticLabel;

  @override
  State<UIKitColorPicker> createState() => _UIKitColorPickerState();
}

class _UIKitColorPickerState extends State<UIKitColorPicker>
    with UIKitPlatformViewMixin<UIKitColorPicker> {
  static final List<Color> _systemPalette = <Color>[
    CupertinoColors.systemRed.color,
    CupertinoColors.systemOrange.color,
    CupertinoColors.systemYellow.color,
    CupertinoColors.systemGreen.color,
    CupertinoColors.systemMint.color,
    CupertinoColors.systemTeal.color,
    CupertinoColors.systemCyan.color,
    CupertinoColors.systemBlue.color,
    CupertinoColors.systemIndigo.color,
    CupertinoColors.systemPurple.color,
    CupertinoColors.systemPink.color,
    CupertinoColors.systemBrown.color,
    CupertinoColors.systemGrey.color,
    CupertinoColors.black,
    CupertinoColors.white,
  ];

  @override
  String get nativeViewType => UIKitNativeViewTypes.colorPicker;

  @override
  bool get measuresSize => true;

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'color': uiKitColorToArgb(widget.value),
  };

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    final argb = call.arguments;
    if (call.method == 'onChanged' && argb is int) {
      widget.onChanged?.call(Color(argb));
    }
    return null;
  }

  @override
  void didUpdateWidget(UIKitColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, widget.renderingMode);
    final enabled = widget.onChanged != null;

    final Widget child;
    if (uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    )) {
      child = uiKitNativeEnabled(
        enabled: enabled,
        child: nativeGlassView(estimatedSize: const Size(60, 44)),
      );
    } else {
      child = GestureDetector(
        onTap: enabled ? () => _pick(mode) : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: _swatch(widget.value, selected: false),
        ),
      );
    }

    if (widget.semanticLabel == null) return child;
    return Semantics(
      label: widget.semanticLabel,
      button: true,
      enabled: enabled,
      child: child,
    );
  }

  Widget _swatch(Color color, {required bool selected}) {
    final ring = Theme.of(context).colorScheme.onSurface;
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? ring : ring.withValues(alpha: 0.2),
          width: selected ? 3 : 1,
        ),
      ),
    );
  }

  Future<void> _pick(UIKitRenderingMode mode) async {
    final palette = widget.swatches ?? _systemPalette;
    Widget grid(BuildContext ctx) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (final c in palette)
              GestureDetector(
                onTap: () => Navigator.of(ctx).pop(c),
                child: _swatch(
                  c,
                  selected: c.toARGB32() == widget.value.toARGB32(),
                ),
              ),
          ],
        ),
      ),
    );

    final Color? picked;
    if (!uiKitUseCustom(mode) && uiKitIsCupertino(context)) {
      picked = await showCupertinoModalPopup<Color>(
        context: context,
        builder: (ctx) => ColoredBox(
          color: CupertinoColors.systemBackground.resolveFrom(ctx),
          child: grid(ctx),
        ),
      );
    } else {
      picked = await showModalBottomSheet<Color>(
        context: context,
        builder: grid,
      );
    }
    if (picked != null && mounted) widget.onChanged?.call(picked);
  }
}
