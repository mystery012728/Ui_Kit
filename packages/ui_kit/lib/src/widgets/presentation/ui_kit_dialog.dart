import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mystery_ui_kit/src/platform_interface/ui_kit_platform_interface.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native.dart';

/// Semantic role for a dialog action.
enum UIKitActionRole {
  /// Default affirmative action.
  normal,

  /// Cancel / dismiss action.
  cancel,

  /// Destructive action.
  destructive,
}

/// Dialog action descriptor.
class UIKitAction {
  /// Creates an action.
  const UIKitAction({
    required this.title,
    required this.onPressed,
    this.role = UIKitActionRole.normal,
    this.id,
    this.sfSymbol,
  });

  /// Optional stable id for native callbacks.
  final String? id;

  /// Optional SF Symbol shown beside the title in native iOS menus.
  final String? sfSymbol;

  /// Action label.
  final String title;

  /// Action callback.
  final VoidCallback onPressed;

  /// Semantic role.
  final UIKitActionRole role;
}

/// Dialog style preference.
enum UIKitDialogStyle {
  /// Adapt to the current platform / prefer native when available.
  automatic,

  /// Force custom Flutter dialog content.
  custom,

  /// Force native host dialog when available.
  native,
}

/// Platform-adaptive / native / custom dialog API.
class UIKitDialog {
  UIKitDialog._();

  /// Shows a dialog using the active rendering mode.
  ///
  /// **Renderer:**
  /// - native / automatic (+ host): genuine UIKit / Android / AppKit alert
  /// - automatic (no host): CupertinoAlertDialog / AlertDialog
  /// - custom: authored Flutter [Dialog]
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? message,
    UIKitDialogStyle style = UIKitDialogStyle.automatic,
    UIKitRenderingMode? renderingMode,
    List<UIKitAction> actions = const <UIKitAction>[],
    Widget? customChild,
  }) async {
    final config = UIKitScope.of(context);
    final mode = renderingMode ?? config.renderingMode;
    final useCustom =
        style == UIKitDialogStyle.custom || mode == UIKitRenderingMode.custom;

    if (useCustom) {
      return showDialog<T>(
        context: context,
        builder: (ctx) {
          return Dialog(
            child:
                customChild ??
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, style: Theme.of(ctx).textTheme.titleLarge),
                      if (message != null) ...[
                        const SizedBox(height: 12),
                        Text(message),
                      ],
                      const SizedBox(height: 24),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        children: [
                          for (final action in actions)
                            TextButton(
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                action.onPressed();
                              },
                              child: Text(action.title),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
          );
        },
      );
    }

    final preferNative =
        style == UIKitDialogStyle.native ||
        mode == UIKitRenderingMode.native ||
        mode == UIKitRenderingMode.automatic;
    final platform = Theme.of(context).platform;
    final isCupertino =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

    if (preferNative && customChild == null) {
      final available = await UIKitNative.isAvailable();
      if (available) {
        final nativeActions = <UIKitNativeAction>[
          for (var i = 0; i < actions.length; i++)
            UIKitNativeAction(
              id: actions[i].id ?? 'action_$i',
              title: actions[i].title,
              role: switch (actions[i].role) {
                UIKitActionRole.destructive =>
                  UIKitNativeActionRole.destructive,
                UIKitActionRole.cancel => UIKitNativeActionRole.cancel,
                UIKitActionRole.normal => UIKitNativeActionRole.normal,
              },
            ),
        ];
        final selected = await UIKitNative.showAlert(
          title: title,
          message: message,
          actions: nativeActions,
        );
        if (selected != null) {
          for (var i = 0; i < actions.length; i++) {
            final id = actions[i].id ?? 'action_$i';
            if (id == selected) {
              actions[i].onPressed();
              break;
            }
          }
        }
        return selected as T?;
      }
      if (mode == UIKitRenderingMode.native) {
        // Explicit native mode without host → documented Flutter fallback.
        debugPrint(
          'UIKitDialog: native host unavailable; falling back to adaptive Flutter.',
        );
      }
    }

    if (!context.mounted) return null;

    if (isCupertino) {
      return showCupertinoDialog<T>(
        context: context,
        builder: (ctx) {
          return CupertinoAlertDialog(
            title: Text(title),
            content: message == null ? null : Text(message),
            actions: [
              for (final action in actions)
                CupertinoDialogAction(
                  isDestructiveAction:
                      action.role == UIKitActionRole.destructive,
                  isDefaultAction: action.role == UIKitActionRole.cancel,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    action.onPressed();
                  },
                  child: Text(action.title),
                ),
            ],
          );
        },
      );
    }

    return showDialog<T>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(title),
          content: message == null ? null : Text(message),
          actions: [
            for (final action in actions)
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  action.onPressed();
                },
                style: action.role == UIKitActionRole.destructive
                    ? TextButton.styleFrom(
                        foregroundColor: Theme.of(ctx).colorScheme.error,
                      )
                    : null,
                child: Text(action.title),
              ),
          ],
        );
      },
    );
  }
}
