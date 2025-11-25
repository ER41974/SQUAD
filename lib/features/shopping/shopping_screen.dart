import 'package:family_hub/features/shopping/shopping_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shoppingLists = ref.watch(shoppingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Courses'),
      ),
      body: ListView.builder(
        itemCount: shoppingLists.length,
        itemBuilder: (context, index) {
          final list = shoppingLists[index];
          return Card(
            margin: const EdgeInsets.all(8.0),
            child: ExpansionTile(
              title: Text(list.title),
              children: [
                ...list.items.map((item) {
                  return CheckboxListTile(
                    title: Text(
                      item.name,
                      style: TextStyle(
                        decoration: item.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    value: item.isCompleted,
                    onChanged: (_) {
                      ref
                          .read(shoppingProvider.notifier)
                          .toggleItem(list.id, item.id);
                    },
                  );
                }).toList(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: TextField(
                    onSubmitted: (value) {
                      if (value.isNotEmpty) {
                        ref
                            .read(shoppingProvider.notifier)
                            .addItem(list.id, value);
                      }
                    },
                    decoration: const InputDecoration(
                      hintText: 'Ajouter un article...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
