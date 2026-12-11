import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/native_text_binding.dart';
import '../_internal/platform_utils.dart';

/// Search field.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → native glass search
/// bar; automatic → CupertinoSearchTextField / SearchBar; custom → TextField.
class UIKitSearchField extends StatefulWidget {
  /// Creates a search field.
  const UIKitSearchField({
    super.key,
    this.controller,
    this.placeholder = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.renderingMode,
    this.semanticLabel,
    this.useLiquidGlass,
    this.textColor,
    this.iconColor,
    this.cursorColor,
    this.height = 44,
  });

  /// Controller.
  final TextEditingController? controller;

  /// Placeholder.
  final String placeholder;

  /// Change callback.
  final ValueChanged<String>? onChanged;

  /// Submit callback.
  final ValueChanged<String>? onSubmitted;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// A11y label.
  final String? semanticLabel;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  /// Native text color (defaults to the theme's on-surface color).
  final Color? textColor;

  /// Native magnifier icon color (defaults to a muted [textColor]).
  final Color? iconColor;

  /// Native cursor color (defaults to the theme's primary color).
  final Color? cursorColor;

  /// Native bar height.
  final double height;

  @override
  State<UIKitSearchField> createState() => _UIKitSearchFieldState();
}

class _UIKitSearchFieldState extends State<UIKitSearchField>
    with
        UIKitPlatformViewMixin<UIKitSearchField>,
        UIKitNativeTextBinding<UIKitSearchField> {
  @override
  String get nativeViewType => UIKitNativeViewTypes.searchBar;

  @override
  TextEditingController? get externalTextController => widget.controller;

  @override
  ValueChanged<String>? get onNativeTextChanged => widget.onChanged;

  @override
  ValueChanged<String>? get onNativeTextSubmitted => widget.onSubmitted;

  ({Color text, Color icon, Color cursor}) _colors(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = widget.textColor ?? scheme.onSurface;
    return (
      text: text,
      icon: widget.iconColor ?? text.withValues(alpha: 0.6),
      cursor: widget.cursorColor ?? scheme.primary,
    );
  }

  @override
  Map<String, dynamic> buildNativeParams() {
    final colors = _colors(context);
    return <String, dynamic>{
      'text': textController.text,
      'placeholder': widget.placeholder,
      'textColor': uiKitColorToArgb(colors.text),
      'iconColor': uiKitColorToArgb(colors.icon),
      'cursorColor': uiKitColorToArgb(colors.cursor),
    };
  }

  @override
  void didUpdateWidget(UIKitSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    rebindTextController();
  }

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, widget.renderingMode);
    final controller = textController;

    final Widget child;
    if (uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    )) {
      final colors = _colors(context);
      // No `updateConfig` on the native host: recreate it when config changes.
      child = KeyedSubtree(
        key: ValueKey<Object>(
          Object.hash(
            widget.placeholder,
            colors.text,
            colors.icon,
            colors.cursor,
          ),
        ),
        child: nativeGlassView(
          width: double.infinity,
          height: widget.height,
          gesture: UIKitNativeGesture.eager,
        ),
      );
    } else if (!uiKitUseCustom(mode) && uiKitIsCupertino(context)) {
      child = CupertinoSearchTextField(
        controller: controller,
        placeholder: widget.placeholder,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
      );
    } else if (!uiKitUseCustom(mode)) {
      child = SearchBar(
        controller: controller,
        hintText: widget.placeholder,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        leading: const Icon(Icons.search),
      );
    } else {
      child = TextField(
        controller: controller,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        decoration: InputDecoration(
          hintText: widget.placeholder,
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
    }

    if (widget.semanticLabel == null) return child;
    return Semantics(
      textField: true,
      label: widget.semanticLabel,
      child: child,
    );
  }
}
