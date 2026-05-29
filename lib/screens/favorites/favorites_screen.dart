import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/canteen_item.dart';
import '../../providers/favorites_provider.dart';
import '../../services/canteen_repository.dart';
import '../../widgets/async_state_widgets.dart';
import '../../widgets/glass_card.dart';
import '../shop/product_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();
    final repo = CanteenRepository();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: StreamBuilder<List<CanteenItemModel>>(
        stream: repo.streamAll(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const ErrorState(message: 'Something went wrong 😢');
          }
          if (!snap.hasData) {
            return const LoadingState(message: 'Loading favorites...');
          }

          final all = snap.data!;
          final filtered = all.where((p) => fav.isFav(p.id)).toList();

          if (filtered.isEmpty) {
            return const EmptyState(message: 'No favorites yet ⭐');
          }

          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final p = filtered[i];
              return GlassCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    p.title,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  subtitle: Text(
                    p.description.isEmpty
                        ? '${p.price}₸ • ${p.category}'
                        : p.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    onPressed: () =>
                        context.read<FavoritesProvider>().toggle(p.id),
                    icon: const Icon(Icons.star_rounded),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProductDetailsScreen(item: p),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
