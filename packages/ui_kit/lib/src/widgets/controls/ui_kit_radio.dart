import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Cross-platform radio button with automatic + custom modes.
///
/// **Renderer:** automatic → CupertinoRadio / Radio (via [RadioGroup]);
/// custom → Radio; native → not yet.
///
/// Wrap sibling radios in [UIKitRadioGroup], or pass [groupValue]/[onChanged]
/// here to create a single-radio local group.
class UIKitRadio<T> extends StatelessWidget {
  /// Creates a radio button.
  const UIKitRadio({
    super.key,
    required this.value,
    this.groupValue,
    this.onChanged,
    this.renderingMode,
    this.activeColor,
    this.semanticLabel,
    this.enabled = true,
  });

  /// This radio's value.
  final T value;

  /// Currently selected group value (local group when [onChanged] is set).
  final T? groupValue;

  /// Change callback (creates a local [RadioGroup] when non-null).
  final ValueChanged<T?>? onChanged;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Active color override.
  final Color? activeColor;

  /// Accessibility label.
  final String? semanticLabel;

  /// Whether the radio is enabled.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);

    Widget radio;
    if (uiKitUseCustom(mode) || !uiKitIsCupertino(context)) {
      radio = Radio<T>(
        value: value,
        activeColor: activeColor,
        enabled: enabled,
      );
    } else {
      radio = CupertinoRadio<T>(
        value: value,
        activeColor: activeColor,
        enabled: enabled,
      );
    }

    final child = onChanged == null
        ? radio
        : RadioGroup<T>(
            groupValue: groupValue,
            onChanged: onChanged!,
            child: radio,
          );

    if (semanticLabel == null) return child;
    return Semantics(
      checked: value == groupValue,
      inMutuallyExclusiveGroup: true,
      label: semanticLabel,
      enabled: enabled && onChanged != null,
      child: child,
    );
  }
}

/// Groups [UIKitRadio] children with a shared selection.
class UIKitRadioGroup<T> extends StatelessWidget {
  /// Creates a radio group.
  const UIKitRadioGroup({
    super.key,
    required this.groupValue,
    required this.onChanged,
    required this.child,
  });

  /// Selected value.
  final T? groupValue;

  /// Selection callback.
  final ValueChanged<T?> onChanged;

  /// Child subtree containing radios.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RadioGroup<T>(
      groupValue: groupValue,
      onChanged: onChanged,
      child: child,
    );
  }
}
