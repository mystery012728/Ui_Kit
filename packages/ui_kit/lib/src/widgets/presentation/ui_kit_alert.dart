import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import 'ui_kit_dialog.dart';

/// Convenience alert API built on [UIKitDialog].
///
/// **Renderer:** same as [UIKitDialog] (Cupertino / Material / custom).
/// Native platform-view alerts → not yet.
class UIKitAlert {
  UIKitAlert._();

  /// Shows a simple alert with optional confirm / cancel actions.
  static Future<bool?> show({
    required BuildContext context,
    required String title,
    String? message,
    String confirmLabel = 'OK',
    String? cancelLabel,
    bool isDestructive = false,
    UIKitRenderingMode? renderingMode,
    UIKitDialogStyle style = UIKitDialogStyle.automatic,
  }) {
    return UIKitDialog.show<bool>(
      context: context,
      title: title,
      message: message,
      style: style,
      renderingMode: renderingMode,
      actions: [
        if (cancelLabel != null)
          UIKitAction(
            title: cancelLabel,
            role: UIKitActionRole.cancel,
            onPressed: () {},
          ),
        UIKitAction(
          title: confirmLabel,
          role: isDestructive
              ? UIKitActionRole.destructive
              : UIKitActionRole.normal,
          onPressed: () {},
        ),
      ],
    ).then((_) => cancelLabel == null ? true : null);
  }
}
