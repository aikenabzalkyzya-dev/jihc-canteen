import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/canteen_item.dart';
import '../../providers/cart_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../services/canteen_repository.dart';
import '../../widgets/async_state_widgets.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/skeleton_list.dart';
import 'product_details_screen.dart';
import 'cart_screen.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = CanteenRepository();
    final cart = context.watch<CartProvider>();

    return Scaffold(
      body: StreamBuilder<List<CanteenItemModel>>(
        stream: repo.streamAll(),
        builder: (context, snap) {
          if (snap.hasError) {
            return ErrorState(message: formatAsyncError(snap.error));
          }
          if (!snap.hasData) {
            return const SkeletonList();
          }
          final items = snap.data!;
          if (items.isEmpty) {
            return const EmptyState(message: 'No products yet 🛒');
          }

          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: items.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              if (i == 0) {
                return GlassCard(
                  child: Row(
                    children: [
                      const Icon(Icons.storefront_rounded),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Canteen Shop',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CartScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.shopping_cart_rounded),
                        label: Text('Cart (${cart.lines.length})'),
                      ),
                    ],
                  ),
                );
              }

              final p = items[i - 1];
              final fav = context.watch<FavoritesProvider>();
              return GlassCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 54,
                      height: 54,
                      child: (p.imageUrl == null || p.imageUrl!.isEmpty)
                          ? Container(
                              color: Colors.white.withValues(alpha: 0.06),
                              child: const Icon(Icons.fastfood_rounded),
                            )
                          : CachedNetworkImage(
                              imageUrl: p.imageUrl!,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  title: Text(
                    p.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    p.description.isEmpty ? p.category : p.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${p.price}₸',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton.filledTonal(
                            onPressed: () =>
                                context.read<FavoritesProvider>().toggle(p.id),
                            icon: Icon(
                              fav.isFav(p.id)
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton.filledTonal(
                            onPressed: () =>
                                context.read<CartProvider>().add(p),
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductDetailsScreen(item: p),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
