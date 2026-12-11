import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

import '../catalog/component_catalog.dart';
import '../state/test_app_state.dart';
import 'component_detail_screen.dart';
import 'inspector_screen.dart';

/// Searchable component gallery home.
class HomeScreen extends StatelessWidget {
  /// Creates the home screen.
  const HomeScreen({
    super.key,
    required this.state,
    required this.catalog,
  });

  /// App state.
  final TestAppState state;

  /// Full catalog.
  final List<CatalogEntry> catalog;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final filtered = _filter(catalog, state.query);
        final grouped = <CatalogCategory, List<CatalogEntry>>{};
        for (final entry in filtered) {
          grouped.putIfAbsent(entry.category, () => []).add(entry);
        }

        return UIKitScaffold(
          navigationBar: UIKitNavigationBar(
            title: const Text('UI_KIT Test App'),
            actions: [
              UIKitIconButton(
                icon: Icons.travel_explore,
                tooltip: 'Inspector',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const InspectorScreen(),
                    ),
                  );
                },
              ),
              UIKitIconButton(
                icon: state.useCustomBrandTheme
                    ? Icons.palette
                    : Icons.palette_outlined,
                tooltip: 'Brand theme',
                onPressed: state.toggleBrandTheme,
              ),
            ],
          ),
          body: UIKitScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: UIKitVStack(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                _modeBar(context),
                _appearanceBar(context),
                UIKitSearchField(
                  placeholder: 'Search components…',
                  onChanged: state.setQuery,
                ),
                FutureBuilder(
                  future: UIKit.inspect(),
                  builder: (context, snapshot) {
                    final report = snapshot.data;
                    return Text(
                      report == null
                          ? 'Inspecting capabilities…'
                          : '${filtered.length} demos · '
                              '${report.platform} ${report.osVersion} · '
                              'native=${report.nativeRenderers.length} · '
                              'fallbacks=${report.fallbackRenderers.length}',
                      style: Theme.of(context).textTheme.bodySmall,
                    );
                  },
                ),
                if (filtered.isEmpty)
                  const UIKitEmptyState(
                    icon: Icons.search_off,
                    title: 'No matches',
                    message: 'Try another search term.',
                  )
                else
                  for (final category in CatalogCategory.values)
                    if (grouped[category]?.isNotEmpty == true)
                      _categorySection(context, category, grouped[category]!),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _modeBar(BuildContext context) {
    return UIKitVStack(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text('Rendering mode', style: Theme.of(context).textTheme.titleSmall),
        UIKitSegmentedControl<UIKitRenderingMode>(
          selected: state.mode,
          segments: const {
            UIKitRenderingMode.native: Text('Native'),
            UIKitRenderingMode.automatic: Text('Auto'),
            UIKitRenderingMode.custom: Text('Custom'),
          },
          onSelectionChanged: (mode) {
            if (mode != null) state.setMode(mode);
          },
        ),
      ],
    );
  }

  Widget _appearanceBar(BuildContext context) {
    return UIKitSegmentedControl<UIKitAppearance>(
      selected: state.appearance,
      segments: const {
        UIKitAppearance.system: Text('System'),
        UIKitAppearance.light: Text('Light'),
        UIKitAppearance.dark: Text('Dark'),
      },
      onSelectionChanged: (value) {
        if (value != null) state.setAppearance(value);
      },
    );
  }

  Widget _categorySection(
    BuildContext context,
    CatalogCategory category,
    List<CatalogEntry> entries,
  ) {
    return UIKitVStack(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        UIKitHStack(
          spacing: 8,
          children: [
            Icon(category.icon, size: 18),
            Text(
              category.label,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        for (final entry in entries)
          UIKitListTile(
            title: Text(entry.title),
            subtitle: Text(entry.subtitle),
            trailing: entry.nativeHost
                ? const Icon(Icons.phone_iphone, size: 18)
                : const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ComponentDetailScreen(entry: entry),
                ),
              );
            },
          ),
        const UIKitDivider(),
      ],
    );
  }

  List<CatalogEntry> _filter(List<CatalogEntry> all, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((entry) {
      final hay = [
        entry.title,
        entry.subtitle,
        entry.category.label,
        ...entry.keywords,
      ].join(' ').toLowerCase();
      return hay.contains(q);
    }).toList(growable: false);
  }
}
