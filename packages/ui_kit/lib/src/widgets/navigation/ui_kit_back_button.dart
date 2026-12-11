import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Adaptive back button.
///
/// **Renderer:** automatic → CupertinoNavigationBarBackButton / BackButton;
/// custom → IconButton; native → not yet.
class UIKitBackButton extends StatelessWidget {
  /// Creates a back button.
  const UIKitBackButton({
    super.key,
    this.onPressed,
    this.renderingMode,
    this.semanticLabel,
  });

  /// Optional override; defaults to [Navigator.maybePop].
  final VoidCallback? onPressed;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Accessibility label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);
    final handler = onPressed ?? () => Navigator.of(context).maybePop();

    final child = uiKitUseCustom(mode)
        ? IconButton(
            onPressed: handler,
            icon: const Icon(Icons.arrow_back),
            tooltip: semanticLabel ?? 'Back',
          )
        : uiKitIsCupertino(context)
            ? CupertinoNavigationBarBackButton(
                onPressed: handler,
              )
            : BackButton(onPressed: handler);

    if (semanticLabel == null) return child;
    return Semantics(label: semanticLabel, button: true, child: child);
  }
}
