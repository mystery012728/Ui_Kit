/// Developer tools for UI_KIT (inspector surfaces).
library;

import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

/// Capability / renderer inspector page.
class UIKitCapabilityExplorer extends StatelessWidget {
  /// Creates the explorer.
  const UIKitCapabilityExplorer({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UI_KIT Capability Explorer')),
      body: FutureBuilder(
        future: UIKit.inspect(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final report = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Platform: ${report.platform}'),
              Text('OS: ${report.osVersion}'),
              const SizedBox(height: 12),
              const Text('Capabilities', style: TextStyle(fontWeight: FontWeight.bold)),
              ...report.capabilities.entries.map(
                (e) => ListTile(
                  dense: true,
                  title: Text(e.key),
                  trailing: Icon(
                    e.value ? Icons.check_circle : Icons.cancel,
                    color: e.value ? Colors.green : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Native renderers', style: TextStyle(fontWeight: FontWeight.bold)),
              ...report.nativeRenderers.map((e) => ListTile(dense: true, title: Text(e))),
              const SizedBox(height: 12),
              const Text('Fallbacks', style: TextStyle(fontWeight: FontWeight.bold)),
              ...report.fallbackRenderers.map((e) => ListTile(dense: true, title: Text(e))),
            ],
          );
        },
      ),
    );
  }
}
