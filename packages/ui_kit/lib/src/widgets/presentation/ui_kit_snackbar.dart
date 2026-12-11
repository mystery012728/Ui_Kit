import 'package:material_ui/material_ui.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';

/// Snackbar presentation API.
///
/// **Renderer:** Material [SnackBar] for automatic + custom.
/// Native Android Snackbar / iOS equivalent → not yet.
class UIKitSnackbar {
  UIKitSnackbar._();

  /// Shows a snackbar.
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show({
    required BuildContext context,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
    UIKitRenderingMode? renderingMode,
    Color? backgroundColor,
  }) {
    final mode = renderingMode ?? UIKitScope.of(context).renderingMode;
    final isCustom = mode == UIKitRenderingMode.custom;

    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        backgroundColor: backgroundColor,
        behavior: isCustom ? SnackBarBehavior.floating : SnackBarBehavior.fixed,
        shape: isCustom
            ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
            : null,
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                onPressed: onAction ?? () {},
              ),
      ),
    );
  }
}
