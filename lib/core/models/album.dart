import 'package:equatable/equatable.dart';

/// Un album photo partagé, ouvert dans son application (Google Photos, iCloud…).
class Album extends Equatable {
  const Album({required this.id, required this.title, required this.url});

  final String id;
  final String title;
  final Uri url;

  /// Accepte un lien seul ou le texte complet copié depuis un partage.
  /// Null s'il ne contient aucun lien https.
  static Uri? parseUrl(String text) {
    final match = RegExp(r'https://\S+').firstMatch(text);
    final url = match == null ? null : Uri.tryParse(match.group(0)!);
    return url != null && url.host.contains('.') ? url : null;
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'url': url.toString(),
  };

  factory Album.fromMap(Map<String, dynamic> map) => Album(
    id: map['id'] as String,
    title: map['title'] as String,
    url: Uri.parse(map['url'] as String),
  );

  @override
  List<Object> get props => [id, title, url];
}
