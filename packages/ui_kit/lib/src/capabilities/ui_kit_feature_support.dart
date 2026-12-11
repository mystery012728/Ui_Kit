import '../renderer/ui_kit_renderer.dart';

/// Describes whether a feature is supported and which renderer is used.
class UIKitFeatureSupport {
  /// Creates a feature-support report.
  const UIKitFeatureSupport({
    required this.isSupported,
    required this.renderer,
    this.fallbackReason,
  });

  /// Whether the requested feature path is available.
  final bool isSupported;

  /// Active renderer for this feature.
  final UIKitRenderer renderer;

  /// Why a fallback was chosen, when applicable.
  final String? fallbackReason;
}
