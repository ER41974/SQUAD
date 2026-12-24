import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remplacé au démarrage par l'instance réelle, voir `main.dart`.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider non initialisé'),
);

/// Vrai si le dernier enregistrement a échoué.
final saveFailedProvider = NotifierProvider<SaveFailedNotifier, bool>(
  SaveFailedNotifier.new,
);

class SaveFailedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool failed) => state = failed;
}

/// Liste d'éléments enregistrée sur le téléphone à chaque modification.
abstract class CollectionNotifier<T> extends Notifier<List<T>> {
  String get storageKey;
  T fromMap(Map<String, dynamic> map);
  Map<String, dynamic> toMap(T item);

  @override
  List<T> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(storageKey);
    if (raw == null) return const [];
    try {
      return [
        for (final item in jsonDecode(raw) as List)
          fromMap(item as Map<String, dynamic>),
      ];
    } catch (error) {
      // Mise de côté plutôt que perdue : la prochaine écriture l'écraserait.
      debugPrint('Données illisibles « $storageKey » : $error');
      prefs.setString('$storageKey.corrupt', raw);
      return const [];
    }
  }

  @protected
  Future<void> save(List<T> items) async {
    state = items;
    final prefs = ref.read(sharedPreferencesProvider);
    final status = ref.read(saveFailedProvider.notifier);
    var saved = false;
    try {
      saved = await prefs.setString(
        storageKey,
        jsonEncode(items.map(toMap).toList()),
      );
    } catch (error) {
      debugPrint('Enregistrement impossible « $storageKey » : $error');
    }
    if (ref.mounted) status.set(!saved);
  }
}
