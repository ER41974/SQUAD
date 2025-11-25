import 'package:equatable/equatable.dart';
import 'package:family_hub/core/models/shopping_item.dart';

class ShoppingList extends Equatable {
  const ShoppingList({
    required this.id,
    required this.title,
    required this.items,
  });

  final String id;
  final String title;
  final List<ShoppingItem> items;

  @override
  List<Object> get props => [id, title, items];
}
