import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../models/item_model.dart';
import '../../../core/widgets/item_card.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../router/route_paths.dart';

class ItemsList extends StatelessWidget {
  final List<ItemModel> items;
  final void Function(ItemModel item)? onItemTap;
  final bool groupByLocation;

  const ItemsList({super.key, required this.items, this.onItemTap,
    this.groupByLocation = true});

  Widget _itemCard(BuildContext context, ItemModel item) => ItemCard(
    key: ValueKey(item.id),
    item: item,
    onTap: () {
      if (onItemTap != null) {
        onItemTap!(item);
      } else {
        context.push(RoutePaths.editItemPath(item.id), extra: item);
      }
    },
  );

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsetsDirectional.fromSTEB(16, 8, 16, 172);
    if (!groupByLocation) {
      return ListView.builder(
        padding: padding,
        itemCount: items.length,
        itemBuilder: (context, index) => _itemCard(context, items[index]),
      );
    }

    final groups = <String, List<ItemModel>>{};
    for (final item in items) {
      final key = item.location.trim().toLowerCase();
      (groups[key] ??= []).add(item);
    }
    final keys = groups.keys.toList()..sort((a, b) {
      if (a.isEmpty) return b.isEmpty ? 0 : 1;
      if (b.isEmpty) return -1;
      return a.compareTo(b);
    });
    return ListView.builder(
      padding: padding,
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final key = keys[index];
        final group = groups[key]!;
        return Card(
          key: ValueKey(key),
          child: ExpansionTile(
            key: PageStorageKey('location:$key'),
            initiallyExpanded: false,
            leading: const Icon(Icons.location_on_outlined),
            title: Text(key.isEmpty ? context.loc.unassignedLocation
                : group.first.location.trim()),
            children: [for (final item in group) _itemCard(context, item)],
          ),
        );
      },
    );
  }
}
