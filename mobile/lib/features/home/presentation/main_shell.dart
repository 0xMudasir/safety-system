import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';

/// The five main screens with the bottom navigation under them (SRS 4.5).
/// Screens opened from a main screen cover the navigation and show a back
/// arrow instead. The phone's back button on another tab returns to Home, so
/// the app is left only from Home.
class MainShell extends StatelessWidget {
  const MainShell({required this.location, required this.child, super.key});

  /// The path of the main screen shown.
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final selected = AppTabRoute.at(location) ?? AppTab.home;
    return PopScope(
      canPop: selected == AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go(AppTab.home.route.path);
        }
      },
      child: Scaffold(
        body: child,
        bottomNavigationBar: AppNavigationBar(
          selected: selected,
          onSelected: (tab) => context.go(tab.route.path),
        ),
      ),
    );
  }
}
