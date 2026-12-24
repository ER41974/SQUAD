import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

/// Un lieu de la famille : maison, école, salle de sport…
class Place extends Equatable {
  const Place({required this.id, required this.name, required this.position});

  final String id;
  final String name;
  final LatLng position;

  /// Itinéraire dans Google Maps, depuis la position actuelle.
  Uri get directionsUrl => Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': '${position.latitude},${position.longitude}',
  });

  Place copyWith({String? name}) =>
      Place(id: id, name: name ?? this.name, position: position);

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'lat': position.latitude,
    'lng': position.longitude,
  };

  factory Place.fromMap(Map<String, dynamic> map) => Place(
    id: map['id'] as String,
    name: map['name'] as String,
    position: LatLng(
      (map['lat'] as num).toDouble(),
      (map['lng'] as num).toDouble(),
    ),
  );

  @override
  List<Object> get props => [id, name, position];
}
