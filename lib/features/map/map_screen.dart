import 'package:family_hub/core/models/place.dart';
import 'package:family_hub/core/widgets/dialogs.dart';
import 'package:family_hub/features/map/location_service.dart';
import 'package:family_hub/features/map/places_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  static const _streetZoom = 15.0;

  final _map = MapController();
  LatLng? _me;
  bool _locating = false;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    final result = await ref.read(locationServiceProvider).locate();
    if (!mounted) return;
    setState(() => _locating = false);
    switch (result) {
      case LocationFound(:final position):
        setState(() => _me = position);
        _map.move(position, _streetZoom);
      case LocationUnavailable(:final message, :final openSettings):
        showMessage(
          context,
          message,
          actionLabel: openSettings == null ? null : 'Réglages',
          onAction: openSettings,
        );
    }
  }

  Future<void> _addPlace(LatLng position) async {
    final name = await askName(context, title: 'Nouveau lieu');
    if (name != null) ref.read(placesProvider.notifier).add(name, position);
  }

  void _showPlace(Place place) => showModalBottomSheet<void>(
    context: context,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(
              place.name,
              style: Theme.of(sheet).textTheme.titleLarge,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.directions),
            title: const Text('Itinéraire'),
            onTap: () {
              Navigator.pop(sheet);
              openExternal(context, place.directionsUrl);
            },
          ),
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Renommer'),
            onTap: () async {
              Navigator.pop(sheet);
              final name = await askName(
                context,
                title: 'Renommer le lieu',
                initial: place.name,
              );
              if (name != null) {
                ref.read(placesProvider.notifier).rename(place.id, name);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Supprimer'),
            onTap: () {
              Navigator.pop(sheet);
              ref.read(placesProvider.notifier).remove(place.id);
            },
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final places = ref.watch(placesProvider);
    final scheme = Theme.of(context).colorScheme;
    final me = _me;

    return Scaffold(
      appBar: AppBar(title: const Text('Carte')),
      floatingActionButton: FloatingActionButton(
        onPressed: _locating ? null : _locate,
        tooltip: 'Ma position',
        child: _locating
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 3),
              )
            : const Icon(Icons.my_location),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              // Cadre les lieux enregistrés, sinon le monde entier.
              initialCenter: places.isEmpty
                  ? const LatLng(20, 10)
                  : places.first.position,
              initialZoom: places.isEmpty ? 2 : 13,
              initialCameraFit: places.length > 1
                  ? CameraFit.coordinates(
                      coordinates: [for (final p in places) p.position],
                      padding: const EdgeInsets.all(64),
                      maxZoom: _streetZoom,
                    )
                  : null,
              minZoom: 2,
              maxZoom: 19,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onLongPress: (_, position) => _addPlace(position),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'net.iaforall.family_hub',
                maxNativeZoom: 19,
              ),
              MarkerLayer(
                markers: [
                  if (me != null)
                    Marker(
                      point: me,
                      width: 22,
                      height: 22,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [
                            BoxShadow(color: Colors.black38, blurRadius: 4),
                          ],
                        ),
                      ),
                    ),
                  for (final place in places)
                    Marker(
                      point: place.position,
                      width: 140,
                      height: 68,
                      alignment: Alignment.topCenter,
                      child: _PlaceMarker(
                        place: place,
                        onTap: () => _showPlace(place),
                      ),
                    ),
                ],
              ),
              SimpleAttributionLayer(
                builder: (_) => const Text(
                  'OpenStreetMap contributors',
                  style: TextStyle(fontSize: 12),
                ),
                alignment: Alignment.bottomLeft,
              ),
            ],
          ),
          if (places.isEmpty)
            const Align(
              alignment: Alignment.topCenter,
              child: Card(
                margin: EdgeInsets.all(16),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Appui long sur la carte pour enregistrer un lieu.',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PlaceMarker extends StatelessWidget {
  const _PlaceMarker({required this.place, required this.onTap});

  final Place place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      // La taille du texte ne doit pas déborder du repère sur la carte.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 3),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Text(
                  place.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Icon(Icons.location_on, size: 40, color: scheme.primary),
          ],
        ),
      ),
    );
  }
}
