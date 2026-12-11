/// Capability snapshot returned by a native host.
class UIKitNativeCapabilities {
  /// Creates a capability snapshot.
  const UIKitNativeCapabilities({
    required this.platform,
    required this.osVersion,
    required this.apiVersion,
    required this.features,
    required this.nativeComponents,
  });

  /// Platform id (`ios`, `android`, `macos`, …).
  final String platform;

  /// OS version string from the host.
  final String osVersion;

  /// Host bridge API version.
  final int apiVersion;

  /// Feature flags (e.g. `alert`, `actionSheet`, `share`, `liquidGlass`).
  final Map<String, bool> features;

  /// Component ids with genuine native implementations.
  final List<String> nativeComponents;

  /// Whether a feature is available.
  bool supports(String feature) => features[feature] == true;

  /// Parses from a channel map.
  factory UIKitNativeCapabilities.fromMap(Map<Object?, Object?> map) {
    final featuresRaw = map['features'];
    final features = <String, bool>{};
    if (featuresRaw is Map) {
      featuresRaw.forEach((key, value) {
        features['$key'] = value == true;
      });
    }

    final componentsRaw = map['nativeComponents'];
    final components = <String>[];
    if (componentsRaw is List) {
      for (final item in componentsRaw) {
        components.add('$item');
      }
    }

    return UIKitNativeCapabilities(
      platform: '${map['platform'] ?? 'unknown'}',
      osVersion: '${map['osVersion'] ?? 'unknown'}',
      apiVersion: (map['apiVersion'] as num?)?.toInt() ?? 0,
      features: features,
      nativeComponents: components,
    );
  }

  /// Empty / unavailable host.
  static const unavailable = UIKitNativeCapabilities(
    platform: 'none',
    osVersion: 'unknown',
    apiVersion: 0,
    features: <String, bool>{},
    nativeComponents: <String>[],
  );
}
