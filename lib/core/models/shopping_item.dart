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

  ShoppingItem copyWith({String? name, bool? isCompleted}) => ShoppingItem(
    id: id,
    name: name ?? this.name,
    isCompleted: isCompleted ?? this.isCompleted,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'isCompleted': isCompleted,
  };

  factory ShoppingItem.fromMap(Map<String, dynamic> map) => ShoppingItem(
    id: map['id'] as String,
    name: map['name'] as String,
    isCompleted: map['isCompleted'] as bool,
  );

  @override
  List<Object> get props => [id, name, isCompleted];
}
