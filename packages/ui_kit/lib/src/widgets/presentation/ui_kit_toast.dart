import 'package:material_ui/material_ui.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';

/// Lightweight toast / ephemeral message.
///
/// **Renderer:** Flutter Overlay (automatic + custom). There is no
/// first-party OS toast API on iOS; Android Toast is not claimed as native yet.
class UIKitToast {
  UIKitToast._();

  /// Shows a toast near the bottom of the screen.
  static void show({
    required BuildContext context,
    required String message,
    Duration duration = const Duration(seconds: 2),
    UIKitRenderingMode? renderingMode,
    Color? backgroundColor,
    Color? foregroundColor,
  }) {
    final mode = renderingMode ?? UIKitScope.of(context).renderingMode;
    final overlay = Overlay.of(context);
    final theme = Theme.of(context);
    final isCustom = mode == UIKitRenderingMode.custom;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) {
        return Positioned(
          left: 24,
          right: 24,
          bottom: MediaQuery.of(ctx).padding.bottom + 24,
          child: Material(
            color: Colors.transparent,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: backgroundColor ??
                    (isCustom
                        ? theme.colorScheme.inverseSurface
                        : theme.colorScheme.surfaceContainerHighest),
                borderRadius: BorderRadius.circular(isCustom ? 16 : 8),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: foregroundColor ??
                        (isCustom
                            ? theme.colorScheme.onInverseSurface
                            : theme.colorScheme.onSurface),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);
    Future<void>.delayed(duration, () {
      if (entry.mounted) entry.remove();
    });
  }
}
