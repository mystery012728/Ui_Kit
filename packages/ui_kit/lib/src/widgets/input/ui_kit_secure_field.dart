import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/platform_utils.dart';
import '../controls/ui_kit_icon_button.dart';
import 'ui_kit_text_field.dart';

/// Password / secure text field with native / automatic / custom modes.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → native secure glass
/// text field + glass visibility toggle; automatic → CupertinoTextField /
/// TextField (obscured); custom → styled TextField.
class UIKitSecureField extends StatefulWidget {
  /// Creates a secure field.
  const UIKitSecureField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.renderingMode,
    this.style,
    this.semanticLabel,
    this.showToggle = true,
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

  /// Whether the field is enabled.
  final bool enabled;

  /// Whether to autofocus.
  final bool autofocus;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Optional custom style (honored in custom mode).
  final UIKitTextFieldStyle? style;

  /// Accessibility label.
  final String? semanticLabel;

  /// Whether to show a visibility toggle.
  final bool showToggle;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  /// Optional native glass tint.
  final Color? tint;

  @override
  State<UIKitSecureField> createState() => _UIKitSecureFieldState();
}

class _UIKitSecureFieldState extends State<UIKitSecureField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, widget.renderingMode);
    final Widget child;
    if (uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    )) {
      child = _buildNative(context);
    } else {
      child = uiKitUseCustom(mode)
          ? _buildCustom(context)
          : _buildAutomatic(context);
    }

    if (widget.semanticLabel == null) return child;
    return Semantics(
      textField: true,
      obscured: _obscured,
      label: widget.semanticLabel,
      enabled: widget.enabled,
      child: child,
    );
  }

  Widget _buildNative(BuildContext context) {
    final field = UIKitTextField(
      controller: widget.controller,
      placeholder: widget.placeholder,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      obscureText: _obscured,
      enabled: widget.enabled,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
      tint: widget.tint,
    );
    if (!widget.showToggle) return field;
    return Row(
      children: [
        Expanded(child: field),
        const SizedBox(width: 8),
        UIKitIconButton(
          icon: _obscured ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
          sfSymbol: _obscured ? 'eye' : 'eye.slash',
          onPressed: widget.enabled
              ? () => setState(() => _obscured = !_obscured)
              : null,
          renderingMode: widget.renderingMode,
          useLiquidGlass: widget.useLiquidGlass,
          semanticLabel: _obscured ? 'Show password' : 'Hide password',
        ),
      ],
    );
  }

  Widget _buildAutomatic(BuildContext context) {
    if (uiKitIsCupertino(context)) {
      return CupertinoTextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        placeholder: widget.placeholder,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        obscureText: _obscured,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        keyboardType: TextInputType.visiblePassword,
        autocorrect: false,
        enableSuggestions: false,
        style: widget.style?.style,
        cursorColor: widget.style?.cursorColor,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        suffix: widget.showToggle
            ? CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                onPressed: () => setState(() => _obscured = !_obscured),
                child: Icon(
                  _obscured ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
                  size: 20,
                ),
              )
            : null,
      );
    }

    return TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      obscureText: _obscured,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.visiblePassword,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: const <TextInputFormatter>[],
      style: widget.style?.style,
      cursorColor: widget.style?.cursorColor,
      decoration: InputDecoration(
        hintText: widget.placeholder,
        border: const OutlineInputBorder(),
        suffixIcon: widget.showToggle
            ? IconButton(
                onPressed: () => setState(() => _obscured = !_obscured),
                icon: Icon(_obscured ? Icons.visibility : Icons.visibility_off),
              )
            : null,
      ),
    );
  }

  Widget _buildCustom(BuildContext context) {
    final custom = widget.style;
    final radius = custom?.borderRadius ?? BorderRadius.circular(12);

    return TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      obscureText: _obscured,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.visiblePassword,
      autocorrect: false,
      enableSuggestions: false,
      style: custom?.style,
      cursorColor: custom?.cursorColor,
      decoration:
          custom?.decoration ??
          InputDecoration(
            hintText: widget.placeholder,
            filled: custom?.fillColor != null,
            fillColor: custom?.fillColor,
            border: OutlineInputBorder(borderRadius: radius),
            enabledBorder: OutlineInputBorder(borderRadius: radius),
            focusedBorder: OutlineInputBorder(borderRadius: radius),
            suffixIcon: widget.showToggle
                ? IconButton(
                    onPressed: () => setState(() => _obscured = !_obscured),
                    icon: Icon(
                      _obscured ? Icons.visibility : Icons.visibility_off,
                    ),
                  )
                : null,
          ),
    );
  }
}
