import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

import '../../widgets/demo_frame.dart';

/// Stacks demo.
class StacksDemo extends StatelessWidget {
  /// Creates the demo.
  const StacksDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'VStack / HStack / ZStack',
      child: UIKitVStack(
        spacing: 16,
        children: [
          UIKitHStack(
            spacing: 8,
            children: [
              _box(context, 'A'),
              _box(context, 'B'),
              _box(context, 'C'),
            ],
          ),
          SizedBox(
            height: 80,
            child: UIKitZStack(
              children: [
                Container(color: Theme.of(context).colorScheme.primaryContainer),
                const Center(child: Text('ZStack overlay')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(BuildContext context, String label) {
    return UIKitContainer(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label),
    );
  }
}

/// Container / surface / safe area demo.
class ContainerSurfaceDemo extends StatelessWidget {
  /// Creates the demo.
  const ContainerSurfaceDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'Container / Surface / SafeArea',
      child: UIKitSafeArea(
        child: UIKitSurface(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text('Surface inside SafeArea'),
        ),
      ),
    );
  }
}

/// Scroll / list / divider / spacer demo.
class ScrollListDemo extends StatelessWidget {
  /// Creates the demo.
  const ScrollListDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'ScrollView / List / Divider / Spacer',
      child: SizedBox(
        height: 220,
        child: UIKitList(
          itemCount: 8,
          separatorBuilder: (context, index) => const UIKitDivider(),
          itemBuilder: (context, index) {
            return UIKitListTile(
              title: Text('Row $index'),
              trailing: const UIKitSpacer(width: 8),
              onTap: () {},
            );
          },
        ),
      ),
    );
  }
}
