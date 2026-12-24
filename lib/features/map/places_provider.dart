import 'package:family_hub/core/models/place.dart';
import 'package:family_hub/core/storage/collection_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

final placesProvider = NotifierProvider<PlacesNotifier, List<Place>>(
  PlacesNotifier.new,
);

class PlacesNotifier extends CollectionNotifier<Place> {
  @override
  String get storageKey => 'places';

  @override
  Place fromMap(Map<String, dynamic> map) => Place.fromMap(map);

  @override
  Map<String, dynamic> toMap(Place item) => item.toMap();

  void add(String name, LatLng position) => save([
    ...state,
    Place(id: const Uuid().v4(), name: name, position: position),
  ]);

  void rename(String id, String name) =>
      save([for (final p in state) p.id == id ? p.copyWith(name: name) : p]);

  void remove(String id) => save(state.where((p) => p.id != id).toList());
}
