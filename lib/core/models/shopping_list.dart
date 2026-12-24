import 'package:equatable/equatable.dart';
import 'package:family_hub/core/models/shopping_item.dart';

class ShoppingList extends Equatable {
  const ShoppingList({
    required this.id,
    required this.title,
    this.items = const [],
  });

  final String id;
  final String title;
  final List<ShoppingItem> items;

  Iterable<ShoppingItem> get remaining => items.where((i) => !i.isCompleted);
  Iterable<ShoppingItem> get completed => items.where((i) => i.isCompleted);

  ShoppingList copyWith({String? title, List<ShoppingItem>? items}) =>
      ShoppingList(
        id: id,
        title: title ?? this.title,
        items: items ?? this.items,
      );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'items': items.map((i) => i.toMap()).toList(),
  };

  factory ShoppingList.fromMap(Map<String, dynamic> map) => ShoppingList(
    id: map['id'] as String,
    title: map['title'] as String,
    items: [
      for (final item in map['items'] as List)
        ShoppingItem.fromMap(item as Map<String, dynamic>),
    ],
  );

  @override
  List<Object> get props => [id, title, items];
}
