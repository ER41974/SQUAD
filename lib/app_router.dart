import 'package:family_hub/features/dashboard/dashboard_screen.dart';
import 'package:family_hub/features/dashboard/map_screen.dart';
import 'package:family_hub/features/gallery/gallery_screen.dart';
import 'package:family_hub/features/shopping/shopping_screen.dart';
import 'package:family_hub/features/super_toiles/super_toiles_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum AppRoute {
  dashboard,
  map,
  shopping,
  gallery,
  superToiles,
}

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'shell');

final router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/dashboard',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return ScaffoldWithNavBar(child: child);
      },
      routes: [
        GoRoute(
          path: '/dashboard',
          name: AppRoute.dashboard.name,
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/map',
          name: AppRoute.map.name,
          builder: (context, state) => const MapScreen(),
        ),
        GoRoute(
          path: '/shopping',
          name: AppRoute.shopping.name,
          builder: (context, state) => const ShoppingScreen(),
        ),
        GoRoute(
          path: '/gallery',
          name: AppRoute.gallery.name,
          builder: (context, state) => const GalleryScreen(),
        ),
        GoRoute(
          path: '/super_toiles',
          name: AppRoute.superToiles.name,
          builder: (context, state) => const SuperToilesScreen(),
        ),
      ],
    ),
  ],
);

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({
    required this.child,
    Key? key,
  }) : super(key: key);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Shopping',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.photo_album),
            label: 'Gallery',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.security),
            label: 'Super Toiles',
          ),
        ],
        currentIndex: _calculateSelectedIndex(context),
        onTap: (int idx) => _onItemTapped(idx, context),
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final route = GoRouter.of(context).routerDelegate.currentConfiguration.routes.first.name;
    if (route == AppRoute.dashboard.name) return 0;
    if (route == AppRoute.map.name) return 1;
    if (route == AppRoute.shopping.name) return 2;
    if (route == AppRoute.gallery.name) return 3;
    if (route == AppRoute.superToiles.name) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        GoRouter.of(context).goNamed(AppRoute.dashboard.name);
        break;
      case 1:
        GoRouter.of(context).goNamed(AppRoute.map.name);
        break;
      case 2:
        GoRouter.of(context).goNamed(AppRoute.shopping.name);
        break;
      case 3:
        GoRouter.of(context).goNamed(AppRoute.gallery.name);
        break;
      case 4:
        GoRouter.of(context).goNamed(AppRoute.superToiles.name);
        break;
    }
  }
}
