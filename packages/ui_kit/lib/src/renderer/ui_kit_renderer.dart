/// Concrete rendering implementation used for a component.
enum UIKitRenderer {
  /// Real native platform control / system controller.
  native,

  /// Flutter widget styled to match platform conventions.
  adaptiveFlutter,

  /// Flutter widget rendered to the developer's exact design.
  customFlutter,

  /// Documented fallback when the preferred path is unavailable.
  fallback,
}
