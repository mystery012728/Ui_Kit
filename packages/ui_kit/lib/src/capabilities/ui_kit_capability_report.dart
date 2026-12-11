/// Snapshot of platform capabilities for diagnostics and resolver decisions.
class UIKitCapabilityReport {
  /// Creates a capability report.
  const UIKitCapabilityReport({
    required this.platform,
    required this.osVersion,
    required this.capabilities,
    required this.nativeRenderers,
    required this.fallbackRenderers,
  });

  /// Platform identifier (e.g. `ios`, `android`, `macos`).
  final String platform;

  /// OS version string.
  final String osVersion;

  /// Named capability flags.
  final Map<String, bool> capabilities;

  /// Components that can use a native renderer.
  final List<String> nativeRenderers;

  /// Components that currently fall back.
  final List<String> fallbackRenderers;

  @override
  String toString() {
    return 'UIKitCapabilityReport('
        'platform: $platform, '
        'osVersion: $osVersion, '
        'capabilities: $capabilities)';
  }
}
