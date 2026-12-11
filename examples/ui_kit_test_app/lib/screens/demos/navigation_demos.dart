import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

import '../../widgets/demo_frame.dart';

/// Scaffold / nav / back demo.
class ScaffoldNavDemo extends StatelessWidget {
  /// Creates the demo.
  const ScaffoldNavDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'Scaffold / NavigationBar / BackButton',
      child: SizedBox(
        height: 220,
        child: UIKitScaffold(
          navigationBar: UIKitNavigationBar(
            title: const Text('Nested page'),
            leading: UIKitBackButton(
              onPressed: () {
                UIKitToast.show(context: context, message: 'Back tapped');
              },
            ),
            actions: [
              UIKitIconButton(
                icon: Icons.more_horiz,
                onPressed: () {},
              ),
            ],
          ),
          body: const Center(child: Text('Scaffold body')),
        ),
      ),
    );
  }
}

/// Drawer demo.
class DrawerDemo extends StatelessWidget {
  /// Creates the demo.
  const DrawerDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitDrawer',
      child: SizedBox(
        height: 260,
        child: UIKitScaffold(
          navigationBar: const UIKitNavigationBar(title: Text('Drawer host')),
          drawer: UIKitDrawer(
            child: ListView(
              children: const [
                DrawerHeader(child: Text('UI_KIT')),
                ListTile(title: Text('Home')),
                ListTile(title: Text('Settings')),
              ],
            ),
          ),
          body: Builder(
            builder: (ctx) {
              return Center(
                child: UIKitButton(
                  label: 'Open drawer',
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Tab view demo — colorful body so Liquid Glass on the bottom bar is visible.
class TabViewDemo extends StatelessWidget {
  /// Creates the demo.
  const TabViewDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = UIKitScope.of(context).renderingMode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'UIKitTabView',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Active mode: ${mode.name} · platform theme: '
                '${Theme.of(context).platform.name}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Bottom bar inherits iOS Liquid Glass and floats over the '
                'gradient (extendBody). White cards hide glass — this demo '
                'does not use one.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Expanded(
          child: UIKitTabView(
            tabs: [
              UIKitTabItem(
                label: 'Home',
                icon: Icons.home,
                builder: (_) => const _GlassTabBody(
                  title: 'Home tab',
                  colors: [Color(0xFF1D4ED8), Color(0xFF7C3AED)],
                ),
              ),
              UIKitTabItem(
                label: 'Search',
                icon: Icons.search,
                builder: (_) => const _GlassTabBody(
                  title: 'Search tab',
                  colors: [Color(0xFF059669), Color(0xFF0EA5E9)],
                ),
              ),
              UIKitTabItem(
                label: 'Profile',
                icon: Icons.person,
                builder: (_) => const _GlassTabBody(
                  title: 'Profile tab',
                  colors: [Color(0xFFEA580C), Color(0xFFDB2777)],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GlassTabBody extends StatelessWidget {
  const _GlassTabBody({required this.title, required this.colors});

  final String title;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        itemCount: 12,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
            );
          }
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
            ),
            child: Text(
              'Scroll under glass · row $i',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          );
        },
      ),
    );
  }
}
