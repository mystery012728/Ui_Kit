import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/platform_utils.dart';

/// What a [UIKitDatePicker] edits.
enum UIKitDatePickerMode {
  /// Calendar date only.
  date,

  /// Hour and minute only.
  time,

  /// Date plus hour and minute.
  dateAndTime,
}

/// Compact date / time picker.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → compact SwiftUI
/// `DatePicker`; automatic → button opening a [CupertinoDatePicker] /
/// Material date & time pickers; custom → Material pickers.
class UIKitDatePicker extends StatefulWidget {
  /// Creates a date picker.
  const UIKitDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.minimumDate,
    this.maximumDate,
    this.mode = UIKitDatePickerMode.date,
    this.renderingMode,
    this.useLiquidGlass,
    this.semanticLabel,
  });

  /// Selected date / time.
  final DateTime value;

  /// Change callback. Null disables the picker.
  final ValueChanged<DateTime>? onChanged;

  /// Earliest selectable date.
  final DateTime? minimumDate;

  /// Latest selectable date.
  final DateTime? maximumDate;

  /// Which components are editable.
  final UIKitDatePickerMode mode;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  /// Accessibility label.
  final String? semanticLabel;

  @override
  State<UIKitDatePicker> createState() => _UIKitDatePickerState();
}

class _UIKitDatePickerState extends State<UIKitDatePicker>
    with UIKitPlatformViewMixin<UIKitDatePicker> {
  @override
  String get nativeViewType => UIKitNativeViewTypes.datePicker;

  @override
  bool get measuresSize => true;

  static double? _millis(DateTime? d) => d?.millisecondsSinceEpoch.toDouble();

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'value': _millis(widget.value),
    'min': _millis(widget.minimumDate),
    'max': _millis(widget.maximumDate),
    'mode': widget.mode.name,
  };

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    final millis = call.arguments;
    if (call.method == 'onChanged' && millis is num) {
      widget.onChanged?.call(
        DateTime.fromMillisecondsSinceEpoch(
          millis.round(),
          isUtc: true,
        ).toLocal(),
      );
    }
    return null;
  }

  @override
  void didUpdateWidget(UIKitDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, widget.renderingMode);

    final Widget child;
    if (uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    )) {
      child = uiKitNativeEnabled(
        enabled: widget.onChanged != null,
        child: nativeGlassView(
          estimatedSize: const Size(200, 44),
          gesture: UIKitNativeGesture.eager,
        ),
      );
    } else if (!uiKitUseCustom(mode) && uiKitIsCupertino(context)) {
      child = CupertinoButton(
        onPressed: widget.onChanged == null ? null : _pickCupertino,
        child: Text(_format(context)),
      );
    } else {
      child = TextButton(
        onPressed: widget.onChanged == null ? null : _pickMaterial,
        child: Text(_format(context)),
      );
    }

    if (widget.semanticLabel == null) return child;
    return Semantics(
      label: widget.semanticLabel,
      value: _format(context),
      button: true,
      child: child,
    );
  }

  String _format(BuildContext context) {
    final v = widget.value;
    final l10n = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
    String two(int n) => n.toString().padLeft(2, '0');
    final date =
        l10n?.formatMediumDate(v) ?? '${v.year}-${two(v.month)}-${two(v.day)}';
    final time =
        l10n?.formatTimeOfDay(TimeOfDay.fromDateTime(v)) ??
        '${two(v.hour)}:${two(v.minute)}';
    return switch (widget.mode) {
      UIKitDatePickerMode.date => date,
      UIKitDatePickerMode.time => time,
      UIKitDatePickerMode.dateAndTime => '$date $time',
    };
  }

  Future<void> _pickCupertino() async {
    var picked = widget.value;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        height: 280,
        color: CupertinoColors.systemBackground.resolveFrom(ctx),
        child: SafeArea(
          top: false,
          child: CupertinoDatePicker(
            initialDateTime: widget.value,
            minimumDate: widget.minimumDate,
            maximumDate: widget.maximumDate,
            mode: switch (widget.mode) {
              UIKitDatePickerMode.date => CupertinoDatePickerMode.date,
              UIKitDatePickerMode.time => CupertinoDatePickerMode.time,
              UIKitDatePickerMode.dateAndTime =>
                CupertinoDatePickerMode.dateAndTime,
            },
            onDateTimeChanged: (d) => picked = d,
          ),
        ),
      ),
    );
    if (mounted && picked != widget.value) widget.onChanged?.call(picked);
  }

  Future<void> _pickMaterial() async {
    var result = widget.value;
    if (widget.mode != UIKitDatePickerMode.time) {
      final date = await showDatePicker(
        context: context,
        initialDate: widget.value,
        firstDate: widget.minimumDate ?? DateTime(1900),
        lastDate: widget.maximumDate ?? DateTime(2100),
      );
      if (date == null || !mounted) return;
      result = DateTime(
        date.year,
        date.month,
        date.day,
        result.hour,
        result.minute,
      );
    }
    if (widget.mode != UIKitDatePickerMode.date) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(widget.value),
      );
      if (time == null || !mounted) return;
      result = DateTime(
        result.year,
        result.month,
        result.day,
        time.hour,
        time.minute,
      );
    }
    widget.onChanged?.call(result);
  }
}
