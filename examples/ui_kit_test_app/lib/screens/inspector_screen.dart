import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';
import 'package:ui_kit_devtools/ui_kit_devtools.dart';

/// Renderer inspector — native vs Flutter + fallback reasons.
class InspectorScreen extends StatelessWidget {
  /// Creates the inspector.
  const InspectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UIKitScaffold(
      navigationBar: const UIKitNavigationBar(
        title: Text('Renderer inspector'),
      ),
      body: FutureBuilder(
        future: Future.wait([
          UIKit.inspect(),
          UIKit.nativeAvailable(),
        ]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: UIKitActivityIndicator(semanticLabel: 'Inspecting'),
            );
          }
          final data = snapshot.data!;
          final report = data[0] as UIKitCapabilityReport;
          final available = data[1] as bool;
          final mode = UIKitScope.of(context).renderingMode;

          return UIKitList(
            padding: const EdgeInsets.all(16),
            itemCount: 1,
            itemBuilder: (context, _) {
              return UIKitVStack(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  _card(
                    context,
                    title: 'Runtime',
                    child: UIKitVStack(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        Text('Mode: ${mode.name}'),
                        Text('Dart platform: $defaultTargetPlatform'),
                        Text('Report platform: ${report.platform}'),
                        Text('OS: ${report.osVersion}'),
                        Text('Native host linked: $available'),
                      ],
                    ),
                  ),
                  _card(
                    context,
                    title: 'Capabilities',
                    child: UIKitVStack(
                      children: [
                        for (final e in report.capabilities.entries)
                          UIKitListTile(
                            title: Text(e.key),
                            trailing: Icon(
                              e.value ? Icons.check_circle : Icons.cancel,
                              color: e.value
                                  ? Colors.green
                                  : Theme.of(context).colorScheme.outline,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _card(
                    context,
                    title: 'Genuine native renderers',
                    child: report.nativeRenderers.isEmpty
                        ? const Text(
                            'None — host unavailable or no native components registered.',
                          )
                        : UIKitVStack(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final id in report.nativeRenderers)
                                Text('• $id'),
                            ],
                          ),
                  ),
                  _card(
                    context,
                    title: 'Fallbacks & reasons',
                    child: UIKitVStack(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        for (final id in report.fallbackRenderers)
                          Text('• $id'),
                        const UIKitDivider(),
                        const Text(
                          'Fallback policy: missing native host → adaptive '
                          'Flutter (Cupertino on Apple, Material elsewhere). '
                          'Custom mode never uses system chrome. '
                          'Flutter blur is never reported as Liquid Glass.',
                        ),
                      ],
                    ),
                  ),
                  UIKitButton(
                    label: 'Open Capability Explorer',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const UIKitCapabilityExplorer(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _card(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    return UIKitSurface(
      renderingMode: UIKitRenderingMode.custom,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: UIKitVStack(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          child,
        ],
      ),
    );
  }
}
