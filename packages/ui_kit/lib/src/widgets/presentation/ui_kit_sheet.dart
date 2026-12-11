import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_presenter.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/platform_utils.dart';

/// Bottom sheet / modal sheet that accepts arbitrary Flutter children.
///
/// **Renderer:** [show] → Cupertino sheet / showModalBottomSheet (Flutter
/// content); [showNative] → genuine SwiftUI page sheet (medium/large detents,
/// Liquid Glass on iOS 26+) via the native presenter, falling back to [show].
class UIKitSheet {
  UIKitSheet._();

  /// Presents a native iOS sheet titled [title] (native content only).
  ///
  /// Off iOS, with Liquid Glass disabled, in custom mode, or without the host
  /// plugin, shows [fallback] (or a titled Flutter sheet) via [show] instead.
  static Future<void> showNative({
    required BuildContext context,
    required String title,
    Widget? fallback,
    UIKitRenderingMode? renderingMode,
  }) async {
    if (uiKitShouldUseNativeGlassControl(
          context,
          renderingMode: renderingMode,
        ) &&
        await UIKitNativePresenter.presentSheet(title: title)) {
      return;
    }
    if (!context.mounted) return;
    await show<void>(
      context: context,
      renderingMode: renderingMode,
      child:
          fallback ??
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
    );
  }

  /// Shows a sheet with [child] content.
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    UIKitRenderingMode? renderingMode,
    bool isDismissible = true,
    bool enableDrag = true,
    Color? backgroundColor,
    double? heightFactor,
  }) {
    final mode = renderingMode ?? UIKitScope.of(context).renderingMode;
    final content = heightFactor == null
        ? child
        : FractionallySizedBox(heightFactor: heightFactor, child: child);

    if (mode == UIKitRenderingMode.custom || !uiKitIsCupertino(context)) {
      return showModalBottomSheet<T>(
        context: context,
        isDismissible: isDismissible,
        enableDrag: enableDrag,
        backgroundColor: backgroundColor,
        isScrollControlled: heightFactor != null,
        builder: (ctx) => SafeArea(child: content),
      );
    }

    return showCupertinoModalPopup<T>(
      context: context,
      barrierDismissible: isDismissible,
      builder: (ctx) {
        return Material(
          color:
              backgroundColor ??
              CupertinoColors.systemBackground.resolveFrom(ctx),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          child: SafeArea(top: false, child: content),
        );
      },
    );
  }
}

/// Alias matching the spec name [UIKitBottomSheet].
typedef UIKitBottomSheet = UIKitSheet;
