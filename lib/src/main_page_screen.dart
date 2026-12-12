import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/controllers/full_screen_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class MainPageScreen extends StatelessWidget {
  const MainPageScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final strings = t.common;
    final hideBottomNav = context.select<FullScreenController, bool>(
      (c) => c.isFullScreen,
    );

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: hideBottomNav
          ? null
          : NavigationBar(
              labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
              selectedIndex: navigationShell.currentIndex,
              destinations: [
                NavigationDestination(
                  icon: Icon(Icons.description_outlined),
                  label: strings.navigation.docs,
                ),
                NavigationDestination(
                  icon: Icon(Icons.school_outlined),
                  label: strings.navigation.learn,
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  label: strings.navigation.settings,
                ),
              ],
              onDestinationSelected: _onTap,
            ),
    );
  }

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
