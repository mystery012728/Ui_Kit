import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/platform_utils.dart';
import '../effects/ui_kit_liquid_glass.dart';
import 'ui_kit_icon_button.dart';

/// Floating action button.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → native 56pt
/// circular glass [UIKitIconButton] (SF Symbol from [sfSymbol], else mapped
/// from an [Icon] [child], else `plus`); otherwise Flutter
/// [FloatingActionButton] (on glass chrome on iOS).
class UIKitFloatingActionButton extends StatelessWidget {
  /// Creates a FAB.
  const UIKitFloatingActionButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.tooltip,
    this.backgroundColor,
    this.renderingMode,
    this.semanticLabel,
    this.useLiquidGlass,
    this.sfSymbol,
    this.iconColor,
    this.size = 56,
  });

  /// Press callback.
  final VoidCallback? onPressed;

  /// Child (usually an icon).
  final Widget child;

  /// Tooltip.
  final String? tooltip;

  /// Background (also the native glass tint).
  final Color? backgroundColor;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// A11y label.
  final String? semanticLabel;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  /// Explicit SF Symbol for the iOS native path.
  final String? sfSymbol;

  /// Native symbol color.
  final Color? iconColor;

  /// Native diameter.
  final double size;

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);

    if (uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: renderingMode,
      useLiquidGlass: useLiquidGlass,
    )) {
      final icon = child is Icon ? (child as Icon).icon : null;
      return UIKitIconButton(
        icon: icon ?? CupertinoIcons.add,
        sfSymbol: sfSymbol ?? (icon == null ? 'plus' : null),
        onPressed: onPressed,
        tooltip: tooltip,
        renderingMode: renderingMode,
        useLiquidGlass: useLiquidGlass,
        tint: backgroundColor,
        color: iconColor,
        iconSize: 24,
        size: size,
        semanticLabel: semanticLabel ?? tooltip,
      );
    }

    final wantGlass = useLiquidGlass ?? true;
    final useGlass =
        wantGlass &&
        !uiKitUseCustom(mode) &&
        Theme.of(context).platform == TargetPlatform.iOS &&
        backgroundColor == null;

    final fab = FloatingActionButton(
      onPressed: onPressed,
      tooltip: tooltip,
      backgroundColor: useGlass ? Colors.transparent : backgroundColor,
      elevation: useGlass ? 0 : null,
      focusElevation: useGlass ? 0 : null,
      hoverElevation: useGlass ? 0 : null,
      highlightElevation: useGlass ? 0 : null,
      child: child,
    );

    Widget result = fab;
    if (semanticLabel != null) {
      result = Semantics(button: true, label: semanticLabel, child: fab);
    }

    if (!useGlass) return result;

    return UIKitLiquidGlassChrome(
      role: UIKitGlassRole.button,
      interactive: onPressed != null,
      cornerRadius: 100,
      height: 56,
      width: 56,
      renderingMode: mode,
      child: result,
    );
  }
}
