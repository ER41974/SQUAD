# Family Hub (SQUAD)

Courses, lieux et albums photo de la famille au même endroit. Application Flutter pour Android.

- **Accueil** : ce qu'il reste à acheter, les itinéraires et les albums en un geste.
- **Courses** : plusieurs listes, envoi par WhatsApp ou SMS, collage d'une liste reçue.
- **Carte** : lieux enregistrés par appui long, position actuelle, itinéraire dans Google Maps. Fond OpenStreetMap, sans clé API.
- **Albums** : liens vers les albums partagés (Google Photos, iCloud…).

Les données restent sur le téléphone. Rien n'est encore synchronisé entre les membres de la famille.

## Lancer

```bash
flutter upgrade   # Flutter 3.50 ou plus récent
flutter pub get
flutter run
flutter test
```

## Organisation

| Dossier | Rôle |
|---|---|
| `lib/core/models` | Données immuables et leur format JSON |
| `lib/core/storage` | `CollectionNotifier`, l'enregistrement automatique commun |
| `lib/features/*` | Un dossier par onglet : écran et état (Riverpod) |

Pour ajouter une collection, hériter de `CollectionNotifier` suffit.

## Police

Nunito, sous licence [OFL](assets/fonts/OFL.txt).
