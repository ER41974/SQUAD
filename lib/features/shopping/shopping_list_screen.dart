import 'package:family_hub/app_router.dart';
import 'package:family_hub/core/models/shopping_item.dart';
import 'package:family_hub/core/models/shopping_list.dart';
import 'package:family_hub/core/widgets/dialogs.dart';
import 'package:family_hub/core/widgets/empty_state.dart';
import 'package:family_hub/features/shopping/shopping_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

enum _ListAction { paste, removeCompleted, rename, delete }

class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key, required this.listId});

  final String listId;

  /// Applique une suppression et propose de l'annuler.
  void _removeWithUndo(
    BuildContext context,
    WidgetRef ref,
    ShoppingList list,
    String message,
    void Function(ShoppingNotifier) remove,
  ) {
    final notifier = ref.read(shoppingProvider.notifier);
    final index = ref.read(shoppingProvider).indexWhere((l) => l.id == list.id);
    remove(notifier);
    showMessage(
      context,
      message,
      actionLabel: 'Annuler',
      onAction: () => notifier.restoreList(list, index),
    );
  }

  Future<void> _share(BuildContext context, ShoppingList list) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        title: list.title,
        text: [
          list.title,
          for (final item in list.remaining) '- ${item.name}',
        ].join('\n'),
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    ShoppingList list,
    _ListAction action,
  ) async {
    final notifier = ref.read(shoppingProvider.notifier);
    switch (action) {
      case _ListAction.paste:
        final data = await Clipboard.getData(Clipboard.kTextPlain);
        final text = data?.text?.trim() ?? '';
        if (!context.mounted) return;
        if (text.isEmpty) {
          showMessage(
            context,
            'Copie d\'abord une liste, un article par ligne.',
          );
        } else {
          _removeWithUndo(
            context,
            ref,
            list,
            'Articles ajoutés',
            (n) => n.addItems(list.id, text),
          );
        }
      case _ListAction.removeCompleted:
        _removeWithUndo(
          context,
          ref,
          list,
          'Articles cochés retirés',
          (n) => n.removeCompleted(list.id),
        );
      case _ListAction.rename:
        final title = await askName(
          context,
          title: 'Renommer la liste',
          initial: list.title,
        );
        if (title != null) notifier.renameList(list.id, title);
      case _ListAction.delete:
        _removeWithUndo(
          context,
          ref,
          list,
          '« ${list.title} » supprimée',
          (n) => n.removeList(list.id),
        );
        context.go(AppRoutes.shopping);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref
        .watch(shoppingProvider)
        .where((l) => l.id == listId)
        .firstOrNull;
    if (list == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.shopping_cart_outlined,
          message: "Cette liste n'existe plus.",
        ),
      );
    }

    final notifier = ref.read(shoppingProvider.notifier);
    Widget tile(ShoppingItem item) => _ItemTile(
      key: ValueKey(item.id),
      item: item,
      onToggle: () => notifier.toggleItem(list.id, item.id),
      onRemove: () => _removeWithUndo(
        context,
        ref,
        list,
        '« ${item.name} » supprimé',
        (n) => n.removeItem(list.id, item.id),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(list.title),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.share),
              tooltip: 'Envoyer la liste',
              onPressed: list.remaining.isEmpty
                  ? null
                  : () => _share(context, list),
            ),
          ),
          PopupMenuButton<_ListAction>(
            onSelected: (action) => _onAction(context, ref, list, action),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: _ListAction.paste,
                child: Text('Coller une liste'),
              ),
              PopupMenuItem(
                value: _ListAction.removeCompleted,
                enabled: list.completed.isNotEmpty,
                child: const Text('Retirer les articles cochés'),
              ),
              const PopupMenuItem(
                value: _ListAction.rename,
                child: Text('Renommer'),
              ),
              const PopupMenuItem(
                value: _ListAction.delete,
                child: Text('Supprimer la liste'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: list.items.isEmpty
                ? const EmptyState(
                    icon: Icons.add_shopping_cart,
                    message: 'Ajoute un premier article ci-dessous.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: [
                      ...list.remaining.map(tile),
                      if (list.completed.isNotEmpty)
                        const Padding(
                          padding: EdgeInsets.fromLTRB(4, 16, 4, 4),
                          child: Text('Déjà pris'),
                        ),
                      ...list.completed.map(tile),
                    ],
                  ),
          ),
          _AddItemField(onAdd: (text) => notifier.addItems(list.id, text)),
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onRemove,
  });

  final ShoppingItem item;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: item.isCompleted,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          item.name,
          style: item.isCompleted
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: scheme.onSurfaceVariant,
                )
              : null,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.close, size: 20),
          tooltip: 'Supprimer ${item.name}',
          onPressed: onRemove,
        ),
        onTap: onToggle,
      ),
    );
  }
}

class _AddItemField extends StatefulWidget {
  const _AddItemField({required this.onAdd});

  final ValueChanged<String> onAdd;

  @override
  State<_AddItemField> createState() => _AddItemFieldState();
}

class _AddItemFieldState extends State<_AddItemField> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text.trim().isNotEmpty) widget.onAdd(_controller.text);
    _controller.clear();
    // Le clavier reste ouvert pour enchaîner les articles.
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
    child: TextField(
      controller: _controller,
      focusNode: _focus,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      onEditingComplete: _submit,
      decoration: InputDecoration(
        hintText: 'Ajouter un article',
        suffixIcon: IconButton(
          icon: const Icon(Icons.add_circle),
          tooltip: 'Ajouter',
          onPressed: _submit,
        ),
      ),
    ),
  );
}
