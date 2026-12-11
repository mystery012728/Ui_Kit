import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/platform_utils.dart';
import '../effects/ui_kit_liquid_glass.dart';

/// Cross-platform segmented control with native / automatic / custom modes.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → SwiftUI segmented
/// `Picker` when every segment is a plain [Text]; otherwise
/// CupertinoSlidingSegmentedControl on glass chrome / SegmentedButton.
class UIKitSegmentedControl<T extends Object> extends StatefulWidget {
  /// Creates a segmented control.
  const UIKitSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.renderingMode,
    this.semanticLabel,
    this.useLiquidGlass,
    this.tint,
  });

  /// Segment value → label map (insertion order preserved).
  final Map<T, Widget> segments;

  /// Currently selected value.
  final T? selected;

  /// Called when selection changes.
  final ValueChanged<T?> onSelectionChanged;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Accessibility label.
  final String? semanticLabel;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  /// Optional native selection tint.
  final Color? tint;

  @override
  State<UIKitSegmentedControl<T>> createState() =>
      _UIKitSegmentedControlState<T>();
}

class _UIKitSegmentedControlState<T extends Object>
    extends State<UIKitSegmentedControl<T>>
    with UIKitPlatformViewMixin<UIKitSegmentedControl<T>> {
  /// Plain-text labels, or null when any segment isn't a simple [Text].
  List<String>? get _labels {
    final labels = <String>[];
    for (final w in widget.segments.values) {
      if (w is! Text || w.data == null) return null;
      labels.add(w.data!);
    }
    return labels;
  }

  @override
  String get nativeViewType => UIKitNativeViewTypes.segmented;

  @override
  bool get measuresSize => true;

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'segments': _labels ?? const <String>[],
    'selectedIndex': widget.selected == null
        ? -1
        : widget.segments.keys.toList().indexOf(widget.selected!),
    'tint': uiKitColorToArgbOrNull(widget.tint),
    'brightness': Theme.of(context).brightness.name,
  };

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    final index = call.arguments;
    if (call.method == 'onIndexChanged' && index is int) {
      final keys = widget.segments.keys.toList();
      if (index >= 0 && index < keys.length) {
        widget.onSelectionChanged(keys[index]);
        reconcileNativeValue();
      }
    }
    return null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    syncNativeConfig();
  }

  @override
  void didUpdateWidget(UIKitSegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, widget.renderingMode);
    final native =
        widget.segments.isNotEmpty &&
        _labels != null &&
        uiKitShouldUseNativeGlassControl(
          context,
          renderingMode: widget.renderingMode,
          useLiquidGlass: widget.useLiquidGlass,
        );

    var child = native
        ? nativeGlassView(
            estimatedSize: const Size(200, 32),
            gesture: UIKitNativeGesture.eager,
          )
        : uiKitUseCustom(mode)
        ? _buildCustom(context)
        : _buildAutomatic(context);

    if (widget.semanticLabel != null) {
      child = Semantics(label: widget.semanticLabel, child: child);
    }

    final wantGlass = widget.useLiquidGlass ?? true;
    if (native ||
        !wantGlass ||
        uiKitUseCustom(mode) ||
        Theme.of(context).platform != TargetPlatform.iOS) {
      return child;
    }

    return UIKitLiquidGlassChrome(
      role: UIKitGlassRole.control,
      interactive: true,
      cornerRadius: 14,
      padding: const EdgeInsets.all(4),
      renderingMode: mode,
      child: child,
    );
  }

  Widget _buildAutomatic(BuildContext context) {
    if (uiKitIsCupertino(context)) {
      return CupertinoSlidingSegmentedControl<T>(
        groupValue: widget.selected,
        children: widget.segments,
        onValueChanged: widget.onSelectionChanged,
      );
    }

    return _buildCustom(context);
  }

  Widget _buildCustom(BuildContext context) {
    final selected = widget.selected;
    return SegmentedButton<T>(
      segments: [
        for (final entry in widget.segments.entries)
          ButtonSegment<T>(value: entry.key, label: entry.value),
      ],
      selected: selected == null ? <T>{} : <T>{selected},
      emptySelectionAllowed: true,
      onSelectionChanged: (next) {
        widget.onSelectionChanged(next.isEmpty ? null : next.first);
      },
    );
  }
}
