import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

final locationServiceProvider = Provider((ref) => const LocationService());

sealed class LocationResult {
  const LocationResult();
}

class LocationFound extends LocationResult {
  const LocationFound(this.position);
  final LatLng position;
}

class LocationUnavailable extends LocationResult {
  const LocationUnavailable(this.message, {this.openSettings});
  final String message;
  final VoidCallback? openSettings;
}

class LocationService {
  const LocationService();

  Future<LocationResult> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationUnavailable(
          'La localisation du téléphone est désactivée.',
          openSettings: Geolocator.openLocationSettings,
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
          return const LocationUnavailable('Position non autorisée.');
        case LocationPermission.deniedForever:
          return const LocationUnavailable(
            "La position est bloquée pour l'application.",
            openSettings: Geolocator.openAppSettings,
          );
        case LocationPermission.whileInUse ||
            LocationPermission.always ||
            LocationPermission.unableToDetermine:
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              timeLimit: Duration(seconds: 20),
            ),
          );
          return LocationFound(LatLng(position.latitude, position.longitude));
      }
    } on TimeoutException {
      return const LocationUnavailable(
        'Position introuvable. Réessaie à l\'extérieur.',
      );
    } catch (error) {
      debugPrint('Localisation impossible : $error');
      return const LocationUnavailable('Position indisponible.');
    }
  }
}
