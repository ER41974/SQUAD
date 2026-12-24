import 'package:family_hub/app_router.dart';
import 'package:family_hub/core/widgets/dialogs.dart';
import 'package:family_hub/features/albums/albums_provider.dart';
import 'package:family_hub/features/map/places_provider.dart';
import 'package:family_hub/features/shopping/shopping_list_card.dart';
import 'package:family_hub/features/shopping/shopping_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(shoppingProvider);
    final active = lists.where((l) => l.remaining.isNotEmpty).toList();
    final places = ref.watch(placesProvider);
    final albums = ref.watch(albumsProvider);
    final theme = Theme.of(context);
    final date = DateFormat('EEEE d MMMM', 'fr').format(DateTime.now());

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          children: [
            Text(
              toBeginningOfSentenceCase(date, 'fr'),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            _Section(title: 'Courses', route: AppRoutes.shopping),
            if (active.isEmpty)
              _Hint(
                text: lists.isEmpty
                    ? 'Crée une première liste de courses'
                    : 'Rien à acheter pour le moment',
                route: AppRoutes.shopping,
              )
            else
              for (final list in active) ShoppingListCard(list: list),
            _Section(title: 'Aller à', route: AppRoutes.map),
            if (places.isEmpty)
              const _Hint(
                text: 'Enregistre la maison, l\'école, le travail…',
                route: AppRoutes.map,
              )
            else
              _Chips(
                children: [
                  for (final place in places)
                    ActionChip(
                      avatar: const Icon(Icons.directions, size: 18),
                      label: Text(place.name),
                      onPressed: () =>
                          openExternal(context, place.directionsUrl),
                    ),
                ],
              ),
            _Section(title: 'Albums', route: AppRoutes.albums),
            if (albums.isEmpty)
              const _Hint(
                text: 'Ajoute un album photo partagé',
                route: AppRoutes.albums,
              )
            else
              _Chips(
                children: [
                  for (final album in albums)
                    ActionChip(
                      avatar: const Icon(Icons.photo_album_outlined, size: 18),
                      label: Text(album.title),
                      onPressed: () => openExternal(context, album.url),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.route});

  final String title;
  final String route;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        TextButton(
          onPressed: () => context.go(route),
          child: const Text('Ouvrir'),
        ),
      ],
    ),
  );
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text, required this.route});

  final String text;
  final String route;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(
        text,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      onTap: () => context.go(route),
    ),
  );
}

class _Chips extends StatelessWidget {
  const _Chips({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Wrap(spacing: 8, runSpacing: 8, children: children),
  );
}
