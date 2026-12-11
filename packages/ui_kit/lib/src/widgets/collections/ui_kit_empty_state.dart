import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';
import '../controls/ui_kit_button.dart';

/// Empty-state placeholder.
///
/// **Renderer:** Flutter composition (all modes). Native → N/A.
class UIKitEmptyState extends StatelessWidget {
  /// Creates an empty state.
  const UIKitEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.renderingMode,
  });

  /// Title.
  final String title;

  /// Supporting message.
  final String? message;

  /// Optional icon.
  final IconData? icon;

  /// Optional action label.
  final String? actionLabel;

  /// Action callback.
  final VoidCallback? onAction;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 16),
            ],
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              UIKitButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

/// Skeleton shimmer box.
///
/// **Renderer:** Flutter placeholder. Native → N/A.
class UIKitSkeleton extends StatefulWidget {
  /// Creates a skeleton.
  const UIKitSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius,
    this.renderingMode,
  });

  /// Width.
  final double? width;

  /// Height.
  final double height;

  /// Radius.
  final BorderRadius? borderRadius;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  State<UIKitSkeleton> createState() => _UIKitSkeletonState();
}

class _UIKitSkeletonState extends State<UIKitSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, widget.renderingMode);
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Opacity(
          opacity: 0.4 + (_controller.value * 0.5),
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: base,
              borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
            ),
          ),
        );
      },
    );
  }
}

/// Avatar circle.
///
/// **Renderer:** Flutter. Native → N/A.
class UIKitAvatar extends StatelessWidget {
  /// Creates an avatar.
  const UIKitAvatar({
    super.key,
    this.radius = 24,
    this.image,
    this.initials,
    this.backgroundColor,
    this.renderingMode,
  });

  /// Radius.
  final double radius;

  /// Optional network/asset image provider.
  final ImageProvider? image;

  /// Initials fallback.
  final String? initials;

  /// Background.
  final Color? backgroundColor;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);
    return CircleAvatar(
      radius: radius,
      backgroundColor:
          backgroundColor ?? Theme.of(context).colorScheme.primaryContainer,
      backgroundImage: image,
      child: image == null
          ? Text(
              initials ?? '?',
              style: TextStyle(fontSize: radius * 0.7),
            )
          : null,
    );
  }
}
