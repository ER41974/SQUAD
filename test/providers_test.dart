import 'package:family_hub/core/models/album.dart';
import 'package:family_hub/core/storage/collection_notifier.dart';
import 'package:family_hub/features/albums/albums_provider.dart';
import 'package:family_hub/features/map/places_provider.dart';
import 'package:family_hub/features/shopping/shopping_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> open() async {
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('listes, lieux et albums survivent à un redémarrage', () async {
    final first = await open();
    final shopping = first.read(shoppingProvider.notifier);
    final id = shopping.addList('Supermarché');
    shopping.addItems(id, 'Lait');
    shopping.toggleItem(
      id,
      first.read(shoppingProvider).single.items.single.id,
    );
    first.read(placesProvider.notifier).add('École', const LatLng(48.85, 2.35));
    first
        .read(albumsProvider.notifier)
        .add('Vacances', Uri.parse('https://photos.app.goo.gl/abc'));
    await pumpEventQueue();

    final second = await open();
    expect(second.read(shoppingProvider), first.read(shoppingProvider));
    expect(
      second.read(shoppingProvider).single.items.single.isCompleted,
      isTrue,
    );
    expect(second.read(placesProvider), first.read(placesProvider));
    expect(second.read(albumsProvider), first.read(albumsProvider));
    expect(second.read(saveFailedProvider), isFalse);
  });

  test('coller une liste : puces retirées, doublons décochés', () async {
    final container = await open();
    final shopping = container.read(shoppingProvider.notifier);
    final id = shopping.addList('Courses');
    shopping.addItems(id, 'Lait');
    shopping.toggleItem(
      id,
      container.read(shoppingProvider).single.items.single.id,
    );

    shopping.addItems(id, '- lait\n• Pain\n\n  * Œufs \n☐ Riz');

    final items = container.read(shoppingProvider).single.items;
    expect(items.map((i) => i.name), ['Lait', 'Pain', 'Œufs', 'Riz']);
    expect(items.any((i) => i.isCompleted), isFalse);
  });

  test('annuler remet la liste à sa place', () async {
    final container = await open();
    final shopping = container.read(shoppingProvider.notifier);
    shopping.addList('A');
    final b = shopping.addList('B');
    shopping.addList('C');
    final before = container.read(shoppingProvider);

    shopping.removeList(b);
    shopping.restoreList(before[1], 1);
    expect(container.read(shoppingProvider), before);
  });

  test('des données illisibles sont mises de côté', () async {
    SharedPreferences.setMockInitialValues({'places': '{oops'});
    final container = await open();
    expect(container.read(placesProvider), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('places.corrupt'), '{oops');
  });

  test('lien d’album extrait du texte partagé', () {
    expect(
      Album.parseUrl('Regarde ! https://photos.app.goo.gl/AbC123 à bientôt'),
      Uri.parse('https://photos.app.goo.gl/AbC123'),
    );
    expect(Album.parseUrl('http://photos.google.com/x'), isNull);
    expect(Album.parseUrl('javascript:alert(1)'), isNull);
    expect(Album.parseUrl('https://'), isNull);
    expect(Album.parseUrl(''), isNull);
  });
}
