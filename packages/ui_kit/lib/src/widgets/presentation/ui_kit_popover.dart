import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_presenter.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/platform_utils.dart';

/// Tooltip / lightweight popover.
///
/// **Renderer:** widget → Flutter [Tooltip] anchored to [child];
/// [showNative] → genuine SwiftUI popover via the native presenter
/// (iOS automatic/native with Liquid Glass), else a Flutter dialog.
class UIKitPopover extends StatelessWidget {
  /// Creates a popover anchored to [child] via tooltip semantics.
  const UIKitPopover({
    super.key,
    required this.child,
    required this.message,
    this.renderingMode,
    this.waitDuration = const Duration(milliseconds: 400),
  });

  /// Anchor.
  final Widget child;

  /// Message shown on long-press / hover.
  final String message;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// Delay before showing.
  final Duration waitDuration;

  /// Presents a native iOS popover titled [title]. Completes on dismiss.
  ///
  /// Off iOS, with Liquid Glass disabled, in custom mode, or without the host
  /// plugin, shows a small Flutter dialog with [title] instead.
  static Future<void> showNative({
    required BuildContext context,
    required String title,
    UIKitRenderingMode? renderingMode,
  }) async {
    if (uiKitShouldUseNativeGlassControl(
          context,
          renderingMode: renderingMode,
        ) &&
        await UIKitNativePresenter.presentPopover(title: title)) {
      return;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(title, textAlign: TextAlign.center),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);
    return Tooltip(
      message: message,
      waitDuration: waitDuration,
      decoration: uiKitUseCustom(mode)
          ? BoxDecoration(
              color: Theme.of(context).colorScheme.inverseSurface,
              borderRadius: BorderRadius.circular(8),
            )
          : null,
      child: child,
    );
  }
}
