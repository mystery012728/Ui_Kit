import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../engine/ui_kit_engine.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/native_text_binding.dart';

/// Style tokens for [UIKitTextField] in custom mode.
class UIKitTextFieldStyle {
  /// Creates text field style overrides.
  const UIKitTextFieldStyle({
    this.decoration,
    this.style,
    this.cursorColor,
    this.fillColor,
    this.borderRadius,
  });

  /// Full Material [InputDecoration] override (custom mode).
  final InputDecoration? decoration;

  /// Text style.
  final TextStyle? style;

  /// Cursor color.
  final Color? cursorColor;

  /// Fill color when using default decoration.
  final Color? fillColor;

  /// Border radius for default decoration.
  final BorderRadius? borderRadius;
}

/// Cross-platform text field with native / automatic / custom rendering modes.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → native glass text
/// field for plain single-line input (no [maxLength], [inputFormatters] or
/// [readOnly]; [focusNode], [autofocus] and [keyboardType] are Flutter-only);
/// automatic → CupertinoTextField / TextField; custom → TextField with
/// [UIKitTextFieldStyle].
class UIKitTextField extends StatefulWidget {
  /// Creates a text field.
  const UIKitTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.inputFormatters,
    this.autofocus = false,
    this.readOnly = false,
    this.renderingMode,
    this.style,
    this.semanticLabel,
    this.useLiquidGlass,
    this.tint,
  });

  /// Text editing controller.
  final TextEditingController? controller;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Placeholder / hint text.
  final String? placeholder;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits.
  final ValueChanged<String>? onSubmitted;

  /// Keyboard type.
  final TextInputType? keyboardType;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Whether to obscure text (password).
  final bool obscureText;

  /// Whether the field is enabled.
  final bool enabled;

  /// Max lines (1 = single-line).
  final int? maxLines;

  /// Min lines.
  final int? minLines;

  /// Max character length.
  final int? maxLength;

  /// Input formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether to autofocus.
  final bool autofocus;

  /// Whether the field is read-only.
  final bool readOnly;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Optional custom style (honored in custom mode).
  final UIKitTextFieldStyle? style;

  /// Accessibility label.
  final String? semanticLabel;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  /// Optional native glass tint.
  final Color? tint;

  @override
  State<UIKitTextField> createState() => _UIKitTextFieldState();
}

class _UIKitTextFieldState extends State<UIKitTextField>
    with
        UIKitPlatformViewMixin<UIKitTextField>,
        UIKitNativeTextBinding<UIKitTextField> {
  TextEditingController get controller => textController;
  FocusNode? get focusNode => widget.focusNode;
  String? get placeholder => widget.placeholder;
  ValueChanged<String>? get onChanged => widget.onChanged;
  ValueChanged<String>? get onSubmitted => widget.onSubmitted;
  TextInputType? get keyboardType => widget.keyboardType;
  TextInputAction? get textInputAction => widget.textInputAction;
  bool get obscureText => widget.obscureText;
  bool get enabled => widget.enabled;
  int? get maxLines => widget.maxLines;
  int? get minLines => widget.minLines;
  int? get maxLength => widget.maxLength;
  List<TextInputFormatter>? get inputFormatters => widget.inputFormatters;
  bool get autofocus => widget.autofocus;
  bool get readOnly => widget.readOnly;
  UIKitTextFieldStyle? get style => widget.style;

  @override
  String get nativeViewType => UIKitNativeViewTypes.textField;

  @override
  TextEditingController? get externalTextController => widget.controller;

  @override
  ValueChanged<String>? get onNativeTextChanged => widget.onChanged;

  @override
  ValueChanged<String>? get onNativeTextSubmitted => widget.onSubmitted;

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'text': textController.text,
    'placeholder': placeholder ?? '',
    'obscureText': obscureText,
    'tint': uiKitColorToArgbOrNull(widget.tint),
    'respectAccessibility': UIKitScope.of(context).respectAccessibilitySettings,
  };

  @override
  void didUpdateWidget(UIKitTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    rebindTextController();
  }

  bool get _nativeEligible =>
      maxLines == 1 &&
      (minLines == null || minLines == 1) &&
      maxLength == null &&
      inputFormatters == null &&
      !readOnly;

  @override
  Widget build(BuildContext context) {
    final config = UIKitScope.of(context);
    final mode = widget.renderingMode ?? config.renderingMode;
    UIKitEngine.resolveRenderer(mode: mode, nativeAvailable: false);

    final Widget child;
    if (_nativeEligible &&
        uiKitShouldUseNativeGlassControl(
          context,
          renderingMode: widget.renderingMode,
          useLiquidGlass: widget.useLiquidGlass,
        )) {
      // No `updateConfig` on the native host: recreate it when config changes.
      child = uiKitNativeEnabled(
        enabled: enabled,
        child: KeyedSubtree(
          key: ValueKey<Object?>(
            Object.hash(placeholder, obscureText, widget.tint),
          ),
          child: nativeGlassView(
            width: double.infinity,
            height: 44,
            gesture: UIKitNativeGesture.eager,
          ),
        ),
      );
    } else {
      child = switch (mode) {
        UIKitRenderingMode.native ||
        UIKitRenderingMode.automatic => _buildAutomatic(context),
        UIKitRenderingMode.custom => _buildCustom(context),
      };
    }

    if (widget.semanticLabel == null) return child;
    return Semantics(
      textField: true,
      label: widget.semanticLabel,
      enabled: enabled,
      child: child,
    );
  }

  Widget _buildAutomatic(BuildContext context) {
    final platform = Theme.of(context).platform;
    final isCupertino =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

    if (isCupertino) {
      return CupertinoTextField(
        controller: controller,
        focusNode: focusNode,
        placeholder: placeholder,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        obscureText: obscureText,
        enabled: enabled,
        maxLines: maxLines,
        minLines: minLines,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        autofocus: autofocus,
        readOnly: readOnly,
        style: style?.style,
        cursorColor: style?.cursorColor,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      );
    }

    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      enabled: enabled,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      autofocus: autofocus,
      readOnly: readOnly,
      style: style?.style,
      cursorColor: style?.cursorColor,
      decoration: InputDecoration(
        hintText: placeholder,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _buildCustom(BuildContext context) {
    final custom = style;
    final radius = custom?.borderRadius ?? BorderRadius.circular(12);

    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      enabled: enabled,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      autofocus: autofocus,
      readOnly: readOnly,
      style: custom?.style,
      cursorColor: custom?.cursorColor,
      decoration:
          custom?.decoration ??
          InputDecoration(
            hintText: placeholder,
            filled: custom?.fillColor != null,
            fillColor: custom?.fillColor,
            border: OutlineInputBorder(borderRadius: radius),
            enabledBorder: OutlineInputBorder(borderRadius: radius),
            focusedBorder: OutlineInputBorder(borderRadius: radius),
          ),
    );
  }
}
