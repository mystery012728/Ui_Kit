import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

/// Shared chrome around a component demo.
class DemoFrame extends StatelessWidget {
  /// Creates a demo frame.
  const DemoFrame({
    super.key,
    required this.title,
    required this.child,
    this.notes,
  });

  /// Title.
  final String title;

  /// Demo body.
  final Widget child;

  /// Optional notes.
  final String? notes;

  @override
  Widget build(BuildContext context) {
    final mode = UIKitScope.of(context).renderingMode;
    return UIKitScrollView(
      padding: const EdgeInsets.all(20),
      child: UIKitVStack(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          Text(
            'Active mode: ${mode.name} · platform theme: '
            '${Theme.of(context).platform.name}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (notes != null)
            UIKitSurface(
              renderingMode: UIKitRenderingMode.custom,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(notes!),
            ),
          UIKitSurface(
            renderingMode: UIKitRenderingMode.custom,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Small status chip.
class StatusChip extends StatelessWidget {
  /// Creates a status chip.
  const StatusChip({super.key, required this.label, this.ok = true});

  /// Label.
  final String label;

  /// Success styling.
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final color = ok
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12)),
    );
  }
}
