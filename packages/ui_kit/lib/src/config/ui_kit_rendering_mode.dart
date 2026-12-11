/// How a UI_KIT component should be rendered.
enum UIKitRenderingMode {
  /// Use the platform's real native control when available.
  native,

  /// Adapt visual treatment and interactions to the current platform.
  ///
  /// This is the recommended default.
  automatic,

  /// Render the developer's authored design without platform restyling.
  custom,
}
