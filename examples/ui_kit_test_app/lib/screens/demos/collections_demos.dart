import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

import '../../widgets/demo_frame.dart';

/// List tile demo.
class ListTileDemo extends StatelessWidget {
  /// Creates the demo.
  const ListTileDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitListTile',
      child: UIKitVStack(
        children: [
          UIKitListTile(
            leading: const UIKitAvatar(initials: 'A'),
            title: const Text('Alice'),
            subtitle: const Text('Product designer'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          const UIKitDivider(),
          UIKitListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

/// Empty / skeleton / avatar demo.
class EmptySkeletonAvatarDemo extends StatelessWidget {
  /// Creates the demo.
  const EmptySkeletonAvatarDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'Empty / Skeleton / Avatar',
      child: UIKitVStack(
        spacing: 16,
        children: [
          const UIKitHStack(
            spacing: 12,
            children: [
              UIKitAvatar(initials: 'UK'),
              UIKitSkeleton(width: 120, height: 16),
            ],
          ),
          UIKitEmptyState(
            icon: Icons.inbox_outlined,
            title: 'No items yet',
            message: 'Create your first item to get started.',
            actionLabel: 'Create',
            onAction: () {
              UIKitToast.show(context: context, message: 'Create tapped');
            },
          ),
        ],
      ),
    );
  }
}
