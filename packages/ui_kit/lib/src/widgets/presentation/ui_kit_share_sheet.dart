import 'package:flutter/widgets.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native.dart';
import '../_internal/platform_utils.dart';

/// System share sheet.
///
/// **Renderer:** native → UIActivityViewController / Android Intent share /
/// macOS NSSharingServicePicker when host is available; otherwise no-op with
/// a documented fallback (returns false).
class UIKitShareSheet {
  UIKitShareSheet._();

  /// Shares [text] via the system sheet when native is available.
  ///
  /// Returns `true` if a native host handled the request.
  static Future<bool> show({
    required BuildContext context,
    required String text,
    String? subject,
    UIKitRenderingMode? renderingMode,
  }) async {
    final mode = uiKitResolveMode(context, renderingMode);
    if (mode == UIKitRenderingMode.custom) {
      // Custom mode never forces a system share UI.
      return false;
    }

    final available = await UIKitNative.isAvailable();
    if (!available) return false;

    await UIKitNative.share(text: text, subject: subject);
    return true;
  }
}
