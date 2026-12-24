import 'package:family_hub/core/models/shopping_item.dart';
import 'package:family_hub/core/models/shopping_list.dart';
import 'package:family_hub/core/storage/collection_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

final shoppingProvider = NotifierProvider<ShoppingNotifier, List<ShoppingList>>(
  ShoppingNotifier.new,
);

class ShoppingNotifier extends CollectionNotifier<ShoppingList> {
  @override
  String get storageKey => 'shopping_lists';

  @override
  ShoppingList fromMap(Map<String, dynamic> map) => ShoppingList.fromMap(map);

  @override
  Map<String, dynamic> toMap(ShoppingList item) => item.toMap();

  /// Renvoie l'identifiant de la nouvelle liste.
  String addList(String title) {
    final list = ShoppingList(id: _uuid.v4(), title: title);
    save([...state, list]);
    return list.id;
  }

  void renameList(String listId, String title) =>
      _edit(listId, (list) => list.copyWith(title: title));

  void removeList(String listId) =>
      save(state.where((l) => l.id != listId).toList());

  /// Annule une modification : remet la liste telle qu'elle était, à sa place.
  void restoreList(ShoppingList list, int index) {
    final others = state.where((l) => l.id != list.id).toList();
    save(others..insert(index.clamp(0, others.length), list));
  }

  /// Ajoute un article par ligne. Un article déjà présent et coché est
  /// simplement décoché, pour réutiliser la même liste chaque semaine.
  void addItems(String listId, String text) => _edit(listId, (list) {
    final items = [...list.items];
    for (final line in text.split('\n')) {
      // Une liste copiée d'une note ou d'un message garde souvent ses puces.
      final name = line.replaceFirst(RegExp(r'^\s*[-•*☐☑✓]+\s*'), '').trim();
      if (name.isEmpty) continue;
      final index = items.indexWhere(
        (i) => i.name.toLowerCase() == name.toLowerCase(),
      );
      if (index == -1) {
        items.add(ShoppingItem(id: _uuid.v4(), name: name));
      } else {
        items[index] = items[index].copyWith(isCompleted: false);
      }
    }
    return list.copyWith(items: items);
  });

  void toggleItem(String listId, String itemId) => _edit(
    listId,
    (list) => list.copyWith(
      items: [
        for (final item in list.items)
          item.id == itemId
              ? item.copyWith(isCompleted: !item.isCompleted)
              : item,
      ],
    ),
  );

  void removeItem(String listId, String itemId) => _edit(
    listId,
    (list) =>
        list.copyWith(items: list.items.where((i) => i.id != itemId).toList()),
  );

  void removeCompleted(String listId) =>
      _edit(listId, (list) => list.copyWith(items: list.remaining.toList()));

  void _edit(String listId, ShoppingList Function(ShoppingList) change) =>
      save([for (final l in state) l.id == listId ? change(l) : l]);
}
