import 'package:equatable/equatable.dart';

class ShoppingItem extends Equatable {
  const ShoppingItem({
    required this.id,
    required this.name,
    this.isCompleted = false,
  });

  final String id;
  final String name;
  final bool isCompleted;

  ShoppingItem copyWith({
    String? id,
    String? name,
    bool? isCompleted,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object> get props => [id, name, isCompleted];
}
