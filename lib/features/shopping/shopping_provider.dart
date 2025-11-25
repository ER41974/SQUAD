import 'package:family_hub/core/models/shopping_item.dart';
import 'package:family_hub/core/models/shopping_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

// Mock data for now
final List<ShoppingList> mockShoppingLists = [
  ShoppingList(
    id: uuid.v4(),
    title: 'Supermarché',
    items: [
      ShoppingItem(id: uuid.v4(), name: 'Ketchup', isCompleted: true),
      ShoppingItem(id: uuid.v4(), name: 'Biscuit X'),
      ShoppingItem(id: uuid.v4(), name: 'Lait'),
    ],
  ),
  ShoppingList(
    id: uuid.v4(),
    title: 'Voyage Thaïlande',
    items: [
      ShoppingItem(id: uuid.v4(), name: 'Crème solaire'),
      ShoppingItem(id: uuid.v4(), name: 'Adaptateur'),
    ],
  ),
];

class ShoppingNotifier extends StateNotifier<List<ShoppingList>> {
  ShoppingNotifier() : super(mockShoppingLists);

  void addItem(String listId, String itemName) {
    state = [
      for (final list in state)
        if (list.id == listId)
          ShoppingList(
            id: list.id,
            title: list.title,
            items: [...list.items, ShoppingItem(id: uuid.v4(), name: itemName)],
          )
        else
          list,
    ];
  }

  void toggleItem(String listId, String itemId) {
    state = [
      for (final list in state)
        if (list.id == listId)
          ShoppingList(
            id: list.id,
            title: list.title,
            items: [
              for (final item in list.items)
                if (item.id == itemId)
                  item.copyWith(isCompleted: !item.isCompleted)
                else
                  item,
            ],
          )
        else
          list,
    ];
  }
}

final shoppingProvider =
    StateNotifierProvider<ShoppingNotifier, List<ShoppingList>>((ref) {
  return ShoppingNotifier();
});
