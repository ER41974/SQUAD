import 'package:family_hub/core/models/album.dart';
import 'package:family_hub/core/storage/collection_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final albumsProvider = NotifierProvider<AlbumsNotifier, List<Album>>(
  AlbumsNotifier.new,
);

class AlbumsNotifier extends CollectionNotifier<Album> {
  @override
  String get storageKey => 'albums';

  @override
  Album fromMap(Map<String, dynamic> map) => Album.fromMap(map);

  @override
  Map<String, dynamic> toMap(Album item) => item.toMap();

  void add(String title, Uri url) =>
      save([...state, Album(id: const Uuid().v4(), title: title, url: url)]);

  void remove(String id) => save(state.where((a) => a.id != id).toList());
}
