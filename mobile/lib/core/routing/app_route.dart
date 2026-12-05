/// Every screen's route; screens are added step by step, following the SRS 4.5
/// navigation flow.
enum AppRoute {
  /// SCR-09 Home.
  home('/');

  const AppRoute(this.path);

  final String path;
}
