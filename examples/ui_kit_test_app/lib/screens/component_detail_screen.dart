import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

import '../catalog/component_catalog.dart';

/// Hosts a single component demo.
class ComponentDetailScreen extends StatelessWidget {
  /// Creates the detail screen.
  const ComponentDetailScreen({super.key, required this.entry});

  /// Catalog entry.
  final CatalogEntry entry;

  @override
  Widget build(BuildContext context) {
    return UIKitScaffold(
      navigationBar: UIKitNavigationBar(
        title: Text(entry.title),
        actions: [
          if (entry.nativeHost)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Center(
                child: Text(
                  'NATIVE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: entry.builder(context),
    );
  }
}
