import 'package:family_hub/app_router.dart';
import 'package:family_hub/core/widgets/dialogs.dart';
import 'package:family_hub/core/widgets/empty_state.dart';
import 'package:family_hub/features/shopping/shopping_list_card.dart';
import 'package:family_hub/features/shopping/shopping_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  Future<void> _addList(BuildContext context, WidgetRef ref) async {
    final title = await askName(context, title: 'Nouvelle liste');
    if (title == null || !context.mounted) return;
    final id = ref.read(shoppingProvider.notifier).addList(title);
    context.go(AppRoutes.shoppingList(id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(shoppingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addList(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle liste'),
      ),
      body: lists.isEmpty
          ? const EmptyState(
              icon: Icons.shopping_cart_outlined,
              message:
                  'Crée une première liste : supermarché, pharmacie, '
                  'valises…',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                for (final list in lists) ShoppingListCard(list: list),
              ],
            ),
    );
  }
}
