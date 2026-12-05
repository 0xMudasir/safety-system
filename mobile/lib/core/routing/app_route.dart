/// Every screen's route; screens are added step by step, following the SRS 4.5
/// navigation flow.
enum AppRoute {
  /// SCR-09 Home.
  home('/'),

  /// The widget gallery, in debug builds only (F2, DECISIONS D-027).
  widgetGallery('/dev/widgets');

  const AppRoute(this.path);

  final String path;
}
