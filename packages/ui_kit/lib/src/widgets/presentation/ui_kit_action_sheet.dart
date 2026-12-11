import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mystery_ui_kit/src/platform_interface/ui_kit_platform_interface.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native.dart';
import '../_internal/platform_utils.dart';
import 'ui_kit_dialog.dart';

/// Platform-adaptive / native action sheet.
///
/// **Renderer:**
/// - native / automatic (+ host): UIAlertController.actionSheet /
///   Material BottomSheetDialog / AppKit alert sheet
/// - automatic (no host): CupertinoActionSheet / modal bottom sheet
/// - custom: Material sheet with authored actions
class UIKitActionSheet {
  UIKitActionSheet._();

  /// Shows an action sheet.
  static Future<T?> show<T>({
    required BuildContext context,
    String? title,
    String? message,
    required List<UIKitAction> actions,
    UIKitAction? cancelAction,
    UIKitRenderingMode? renderingMode,
    Widget? customChild,
  }) async {
    final mode = renderingMode ?? UIKitScope.of(context).renderingMode;
    final useCustom =
        mode == UIKitRenderingMode.custom || customChild != null;

    if (useCustom) {
      return showModalBottomSheet<T>(
        context: context,
        builder: (ctx) {
          return customChild ??
              SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          title,
                          style: Theme.of(ctx).textTheme.titleMedium,
                        ),
                      ),
                    if (message != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(message),
                      ),
                    for (final action in actions)
                      ListTile(
                        title: Text(
                          action.title,
                          style: action.role == UIKitActionRole.destructive
                              ? TextStyle(
                                  color: Theme.of(ctx).colorScheme.error,
                                )
                              : null,
                        ),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          action.onPressed();
                        },
                      ),
                    if (cancelAction != null)
                      ListTile(
                        title: Text(cancelAction.title),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          cancelAction.onPressed();
                        },
                      ),
                  ],
                ),
              );
        },
      );
    }

    final preferNative = mode == UIKitRenderingMode.native ||
        mode == UIKitRenderingMode.automatic;
    final cupertino = uiKitIsCupertino(context);

    if (preferNative) {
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
        final nativeCancel = cancelAction == null
            ? null
            : UIKitNativeAction(
                id: cancelAction.id ?? 'cancel',
                title: cancelAction.title,
                role: UIKitNativeActionRole.cancel,
              );
        final selected = await UIKitNative.showActionSheet(
          title: title,
          message: message,
          actions: nativeActions,
          cancelAction: nativeCancel,
        );
        if (selected != null) {
          for (var i = 0; i < actions.length; i++) {
            if ((actions[i].id ?? 'action_$i') == selected) {
              actions[i].onPressed();
              return selected as T?;
            }
          }
          if (cancelAction != null &&
              (cancelAction.id ?? 'cancel') == selected) {
            cancelAction.onPressed();
          }
        }
        return selected as T?;
      }
      if (mode == UIKitRenderingMode.native) {
        debugPrint(
          'UIKitActionSheet: native host unavailable; falling back to adaptive Flutter.',
        );
      }
    }

    if (!context.mounted) return null;

    if (cupertino) {
      return showCupertinoModalPopup<T>(
        context: context,
        builder: (ctx) {
          return CupertinoActionSheet(
            title: title == null ? null : Text(title),
            message: message == null ? null : Text(message),
            actions: [
              for (final action in actions)
                CupertinoActionSheetAction(
                  isDestructiveAction:
                      action.role == UIKitActionRole.destructive,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    action.onPressed();
                  },
                  child: Text(action.title),
                ),
            ],
            cancelButton: cancelAction == null
                ? null
                : CupertinoActionSheetAction(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      cancelAction.onPressed();
                    },
                    child: Text(cancelAction.title),
                  ),
          );
        },
      );
    }

    return showModalBottomSheet<T>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null)
                ListTile(
                  title: Text(title),
                  subtitle: message == null ? null : Text(message),
                ),
              for (final action in actions)
                ListTile(
                  title: Text(
                    action.title,
                    style: action.role == UIKitActionRole.destructive
                        ? TextStyle(color: Theme.of(ctx).colorScheme.error)
                        : null,
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    action.onPressed();
                  },
                ),
              if (cancelAction != null)
                ListTile(
                  title: Text(cancelAction.title),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    cancelAction.onPressed();
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
