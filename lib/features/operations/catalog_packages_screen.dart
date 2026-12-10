import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/feshta_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/catalog_item_model.dart';

class CatalogPackagesScreen extends ConsumerStatefulWidget {
  const CatalogPackagesScreen({super.key});

  @override
  ConsumerState<CatalogPackagesScreen> createState() =>
      _CatalogPackagesScreenState();
}

class _CatalogPackagesScreenState extends ConsumerState<CatalogPackagesScreen> {
  CatalogCategory? _category;

  Future<void> _showAddItemDialog() async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    var selectedCategory = CatalogCategory.food;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Catalog Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Item Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price (ETB)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<CatalogCategory>(
                  value: selectedCategory,
                  items: CatalogCategory.values
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.label),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setDialogState(() => selectedCategory = v);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final price = double.tryParse(priceCtrl.text) ?? 0;
                if (nameCtrl.text.trim().isEmpty || price <= 0) return;
                ref.read(catalogProvider.notifier).addItem(
                      CatalogItem(
                        id: 'item-${DateTime.now().millisecondsSinceEpoch}',
                        name: nameCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        category: selectedCategory,
                        price: price,
                        unit: selectedCategory == CatalogCategory.food ||
                                selectedCategory == CatalogCategory.drinks
                            ? 'per guest'
                            : 'package',
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(catalogProvider);
    final filtered = _category == null
        ? items
        : items.where((i) => i.category == _category).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalog & Services'),
        actions: [
          IconButton(
            onPressed: _showAddItemDialog,
            icon: const Icon(Icons.add),
            tooltip: 'Add Item',
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                const SizedBox(width: 8),
                ...CatalogCategory.values.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c.label),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = filtered[index];
                return FeshtaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.category.label,
                            style: AppTypography.bodySmall(
                              color: AppColors.champagneGold,
                            ),
                          ),
                          StatusBadge(
                            label: item.isActive ? 'Active' : 'Inactive',
                            color: item.isActive
                                ? AppColors.success
                                : AppColors.warmGray,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(item.name, style: AppTypography.heading3()),
                      const SizedBox(height: 4),
                      Text(
                        '${Formatters.currency(item.price)} / ${item.unit}',
                        style: AppTypography.label(),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => ref
                                .read(catalogProvider.notifier)
                                .toggleActive(item.id),
                            child: Text(
                              item.isActive ? 'Deactivate' : 'Activate',
                            ),
                          ),
                          TextButton(
                            onPressed: () => ref
                                .read(catalogProvider.notifier)
                                .deleteItem(item.id),
                            child: Text(
                              'Delete',
                              style: AppTypography.label(color: AppColors.error),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
