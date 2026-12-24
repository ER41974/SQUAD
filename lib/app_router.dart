import 'package:family_hub/core/storage/collection_notifier.dart';
import 'package:family_hub/features/albums/albums_screen.dart';
import 'package:family_hub/features/dashboard/dashboard_screen.dart';
import 'package:family_hub/features/map/map_screen.dart';
import 'package:family_hub/features/shopping/shopping_list_screen.dart';
import 'package:family_hub/features/shopping/shopping_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRoutes {
  static const dashboard = '/dashboard';
  static const shopping = '/shopping';
  static const map = '/map';
  static const albums = '/albums';

  static String shoppingList(String id) => '$shopping/$id';
}

GoRouter createRouter() => GoRouter(
  initialLocation: AppRoutes.dashboard,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => _HomeShell(shell: shell),
      branches: [
        _branch(AppRoutes.dashboard, const DashboardScreen()),
        _branch(
          AppRoutes.shopping,
          const ShoppingScreen(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (_, state) =>
                  ShoppingListScreen(listId: state.pathParameters['id']!),
            ),
          ],
        ),
        _branch(AppRoutes.map, const MapScreen()),
        _branch(AppRoutes.albums, const AlbumsScreen()),
      ],
    ),
  ],
);

StatefulShellBranch _branch(
  String path,
  Widget screen, {
  List<RouteBase> routes = const [],
}) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => screen, routes: routes)],
);

class _HomeShell extends ConsumerWidget {
  const _HomeShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saveFailed = ref.watch(saveFailedProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: shell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (saveFailed)
            Container(
              width: double.infinity,
              color: scheme.errorContainer,
              padding: const EdgeInsets.all(12),
              child: Text(
                "La dernière modification n'est pas enregistrée. Libère de "
                "l'espace sur le téléphone.",
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
          NavigationBar(
            selectedIndex: shell.currentIndex,
            // Un second appui sur l'onglet actif revient à son premier écran.
            onDestinationSelected: (index) => shell.goBranch(
              index,
              initialLocation: index == shell.currentIndex,
            ),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Accueil',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_cart_outlined),
                selectedIcon: Icon(Icons.shopping_cart),
                label: 'Courses',
              ),
              NavigationDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map),
                label: 'Carte',
              ),
              NavigationDestination(
                icon: Icon(Icons.photo_library_outlined),
                selectedIcon: Icon(Icons.photo_library),
                label: 'Albums',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
