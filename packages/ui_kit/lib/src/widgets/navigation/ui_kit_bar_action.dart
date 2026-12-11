import 'package:cupertino_ui/cupertino_ui.dart';

import '../../native/ui_kit_sf_symbol.dart';

/// A single icon action in a [UIKitNavigationBar] or [UIKitToolbar].
///
/// On the iOS native path the icon is the SF Symbol [sfSymbol] (or the
/// mapping of [icon]); Flutter fallbacks render [icon].
class UIKitBarAction {
  /// Creates a bar action.
  const UIKitBarAction({
    required this.id,
    this.sfSymbol,
    this.icon,
    this.onPressed,
    this.tint,
    this.iconColor,
    this.semanticLabel,
  }) : assert(
         sfSymbol != null || icon != null,
         'Provide an sfSymbol and/or a Flutter icon.',
       );

  /// Stable identifier used to route native taps back to [onPressed].
  final String id;

  /// SF Symbol name for the iOS native path (e.g. `chevron.left`).
  final String? sfSymbol;

  /// Flutter icon for fallbacks (and SF Symbol mapping when [sfSymbol] is null).
  final IconData? icon;

  /// Tap callback. Null disables the action.
  final VoidCallback? onPressed;

  /// Optional per-action glass tint (overrides any bar-level tint).
  final Color? tint;

  /// Optional per-action icon color (overrides any bar-level icon color).
  final Color? iconColor;

  /// Accessibility label.
  final String? semanticLabel;

  /// Flutter icon to draw on fallback paths.
  IconData get fallbackIcon => icon ?? CupertinoIcons.circle;

  /// SF Symbol to send to native hosts.
  String get resolvedSfSymbol =>
      uiKitResolveSfSymbol(fallbackIcon, sfSymbol: sfSymbol);
}
