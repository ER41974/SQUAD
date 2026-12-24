import 'package:family_hub/app_router.dart';
import 'package:family_hub/core/models/shopping_list.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ShoppingListCard extends StatelessWidget {
  const ShoppingListCard({super.key, required this.list});

  final ShoppingList list;

  @override
  Widget build(BuildContext context) {
    final remaining = list.remaining.toList();
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(
          list.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          list.items.isEmpty
              ? 'Liste vide'
              : remaining.isEmpty
              ? 'Tout est pris'
              : remaining.map((i) => i.name).join(', '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: remaining.isEmpty
            ? Icon(
                list.items.isEmpty ? Icons.chevron_right : Icons.check_circle,
                color: scheme.primary,
              )
            : Badge(
                label: Text('${remaining.length}'),
                backgroundColor: scheme.primary,
                textColor: scheme.onPrimary,
                largeSize: 24,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
        onTap: () => context.go(AppRoutes.shoppingList(list.id)),
      ),
    );
  }
}
