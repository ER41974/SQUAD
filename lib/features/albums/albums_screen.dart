import 'package:family_hub/core/models/album.dart';
import 'package:family_hub/core/widgets/dialogs.dart';
import 'package:family_hub/core/widgets/empty_state.dart';
import 'package:family_hub/features/albums/albums_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AlbumsScreen extends ConsumerWidget {
  const AlbumsScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final album = await showDialog<(String, Uri)>(
      context: context,
      builder: (_) => const _AlbumDialog(),
    );
    if (album == null) return;
    ref.read(albumsProvider.notifier).add(album.$1, album.$2);
  }

  Future<void> _confirmRemove(
    BuildContext context,
    WidgetRef ref,
    Album album,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Retirer « ${album.title} » ?'),
        content: const Text(
          "Le lien est retiré d'ici. Les photos restent en place.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) ref.read(albumsProvider.notifier).remove(album.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Albums')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context, ref),
        icon: const Icon(Icons.add_link),
        label: const Text('Ajouter un album'),
      ),
      body: albums.isEmpty
          ? const EmptyState(
              icon: Icons.photo_library_outlined,
              message:
                  'Dans Google Photos, ouvre un album partagé, copie son lien '
                  'puis colle-le ici.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                for (final album in albums)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.photo_album_outlined),
                      title: Text(album.title),
                      subtitle: Text(album.url.host),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        tooltip: 'Retirer ${album.title}',
                        onPressed: () => _confirmRemove(context, ref, album),
                      ),
                      onTap: () => openExternal(context, album.url),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _AlbumDialog extends StatefulWidget {
  const _AlbumDialog();

  @override
  State<_AlbumDialog> createState() => _AlbumDialogState();
}

class _AlbumDialogState extends State<_AlbumDialog> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _link = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _link.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, (_title.text.trim(), Album.parseUrl(_link.text)!));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Nouvel album'),
    scrollable: true,
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _title,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Nom'),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Donne un nom' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _link,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(labelText: 'Lien de partage'),
            validator: (value) => Album.parseUrl(value ?? '') == null
                ? 'Colle un lien qui commence par https://'
                : null,
            onFieldSubmitted: (_) => _submit(),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Ajouter')),
    ],
  );
}
