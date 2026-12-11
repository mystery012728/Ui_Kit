import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

import '../../widgets/demo_frame.dart';

/// Theme tokens demo.
class ThemeTokensDemo extends StatelessWidget {
  /// Creates the demo.
  const ThemeTokensDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UIKitTheme.of(context);
    return DemoFrame(
      title: 'Theme tokens',
      notes: 'Toggle brand theme from the home app bar.',
      child: UIKitVStack(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Primary: ${theme.colorScheme.primary}'),
          Text(
            'Radius sm/md/lg/xl: '
            '${theme.radius.sm}/${theme.radius.md}/${theme.radius.lg}/${theme.radius.xl}',
          ),
          Text(
            'Spacing sm/md/lg: '
            '${theme.spacing.sm}/${theme.spacing.md}/${theme.spacing.lg}',
          ),
          Text(
            'Elevation L1/L2/L3: '
            '${theme.elevation.level1}/${theme.elevation.level2}/${theme.elevation.level3}',
          ),
          Text('Motion normal: ${theme.motion.normal}'),
          UIKitMaterial(
            elevation: theme.elevation.level2,
            borderRadius: BorderRadius.circular(theme.radius.lg),
            padding: EdgeInsets.all(theme.spacing.md),
            child: const Text('Token-driven material card'),
          ),
        ],
      ),
    );
  }
}

/// Animation demo.
class AnimationDemo extends StatefulWidget {
  /// Creates the demo.
  const AnimationDemo({super.key});

  @override
  State<AnimationDemo> createState() => _AnimationDemoState();
}

class _AnimationDemoState extends State<AnimationDemo> {
  bool alt = false;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    final duration = UIKitTheme.of(context).motion.normal;

    return DemoFrame(
      title: 'Animations',
      notes: reduce
          ? 'Reduced motion is enabled — duration forced near zero.'
          : 'Uses UIKitTheme motion tokens.',
      child: UIKitVStack(
        spacing: 16,
        children: [
          AnimatedSwitcher(
            duration: reduce ? Duration.zero : duration,
            child: Container(
              key: ValueKey(alt),
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: alt
                    ? Theme.of(context).colorScheme.tertiaryContainer
                    : Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(alt ? 'State B' : 'State A'),
            ),
          ),
          UIKitButton(
            label: 'Toggle animated state',
            onPressed: () => setState(() => alt = !alt),
          ),
        ],
      ),
    );
  }
}
