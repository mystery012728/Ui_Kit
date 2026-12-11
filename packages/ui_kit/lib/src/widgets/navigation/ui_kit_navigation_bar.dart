import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/platform_utils.dart';
import '../controls/ui_kit_icon_button.dart';
import '../effects/ui_kit_liquid_glass.dart';
import 'ui_kit_bar_action.dart';

/// Adaptive app / navigation bar.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → Flutter layout of
/// native circular glass [UIKitIconButton]s ([leadingActions] /
/// [trailingActions], implied back button) around a centered [title], like
/// the iOS 26 floating bar; otherwise CupertinoNavigationBar / AppBar on a
/// glass bar underlay.
class UIKitNavigationBar extends StatelessWidget
    implements PreferredSizeWidget {
  /// Creates a navigation bar.
  const UIKitNavigationBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.backgroundColor,
    this.renderingMode,
    this.automaticallyImplyLeading = true,
    this.useLiquidGlass,
    this.leadingActions = const <UIKitBarAction>[],
    this.trailingActions = const <UIKitBarAction>[],
    this.tint,
    this.iconColor,
  });

  /// Title widget or text via [Text].
  final Widget? title;

  /// Leading widget.
  final Widget? leading;

  /// Trailing actions.
  final List<Widget>? actions;

  /// Background color override.
  final Color? backgroundColor;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Whether to imply a leading back button.
  final bool automaticallyImplyLeading;

  /// Override Liquid Glass on the bar.
  final bool? useLiquidGlass;

  /// Icon actions placed after [leading] (native glass icon buttons on iOS).
  final List<UIKitBarAction> leadingActions;

  /// Icon actions placed before [actions] (native glass icon buttons on iOS).
  final List<UIKitBarAction> trailingActions;

  /// Glass tint for action buttons (per-action [UIKitBarAction.tint] wins).
  final Color? tint;

  /// Icon color for action buttons (per-action [UIKitBarAction.iconColor] wins).
  final Color? iconColor;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  Widget _actionButton(UIKitBarAction a) => UIKitIconButton(
    icon: a.fallbackIcon,
    sfSymbol: a.resolvedSfSymbol,
    onPressed: a.onPressed,
    tint: a.tint ?? tint,
    color: a.iconColor ?? iconColor,
    renderingMode: renderingMode,
    useLiquidGlass: useLiquidGlass,
    semanticLabel: a.semanticLabel,
  );

  Widget? _flutterLeading() {
    if (leadingActions.isEmpty) return leading;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [?leading, for (final a in leadingActions) _actionButton(a)],
    );
  }

  List<Widget>? _flutterActions() {
    if (trailingActions.isEmpty) return actions;
    return [for (final a in trailingActions) _actionButton(a), ...?actions];
  }

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);

    if (uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: renderingMode,
      useLiquidGlass: useLiquidGlass,
    )) {
      return _buildNative(context);
    }

    final wantGlass = useLiquidGlass ?? true;
    final useGlass =
        wantGlass &&
        !uiKitUseCustom(mode) &&
        Theme.of(context).platform == TargetPlatform.iOS &&
        backgroundColor == null;
    final leadingWidget = _flutterLeading();
    final trailing = _flutterActions();

    if (uiKitUseCustom(mode) || !uiKitIsCupertino(context)) {
      final bar = AppBar(
        title: title,
        leading: leadingWidget,
        actions: trailing,
        backgroundColor: useGlass ? Colors.transparent : backgroundColor,
        elevation: useGlass ? 0 : null,
        scrolledUnderElevation: useGlass ? 0 : null,
        automaticallyImplyLeading: automaticallyImplyLeading,
      );
      if (!useGlass) return bar;
      return PreferredSize(
        preferredSize: preferredSize,
        child: UIKitGlassBarBackground(renderingMode: mode, child: bar),
      );
    }

    final cupertino = CupertinoNavigationBar(
      middle: title,
      leading: leadingWidget,
      trailing: trailing == null || trailing.isEmpty
          ? null
          : Row(mainAxisSize: MainAxisSize.min, children: trailing),
      backgroundColor: useGlass ? Colors.transparent : backgroundColor,
      border: useGlass ? Border.all(color: Colors.transparent) : null,
      automaticallyImplyLeading: automaticallyImplyLeading,
    );

    if (!useGlass) return cupertino;

    return PreferredSize(
      preferredSize: preferredSize,
      child: UIKitGlassBarBackground(renderingMode: mode, child: cupertino),
    );
  }

  Widget _buildNative(BuildContext context) {
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final leadingItems = <Widget>[
      ?leading,
      for (final a in leadingActions) _actionButton(a),
    ];
    if (leadingItems.isEmpty && automaticallyImplyLeading && canPop) {
      leadingItems.add(
        UIKitIconButton(
          icon: CupertinoIcons.back,
          sfSymbol: 'chevron.left',
          onPressed: () => Navigator.maybePop(context),
          tint: tint,
          color: iconColor,
          renderingMode: renderingMode,
          useLiquidGlass: useLiquidGlass,
          semanticLabel: 'Back',
        ),
      );
    }
    final trailingItems = <Widget>[
      for (final a in trailingActions) _actionButton(a),
      ...?actions,
    ];

    Widget bar = SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: preferredSize.height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (title != null)
                Center(
                  child: DefaultTextStyle.merge(
                    style: CupertinoTheme.of(
                      context,
                    ).textTheme.navTitleTextStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    child: title!,
                  ),
                ),
              Row(
                children: [
                  for (final w in leadingItems) ...[
                    w,
                    const SizedBox(width: 8),
                  ],
                  const Spacer(),
                  for (final w in trailingItems) ...[
                    const SizedBox(width: 8),
                    w,
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (backgroundColor != null) {
      bar = ColoredBox(color: backgroundColor!, child: bar);
    }
    return bar;
  }
}

/// Alias matching the spec name [UIKitAppBar].
typedef UIKitAppBar = UIKitNavigationBar;
