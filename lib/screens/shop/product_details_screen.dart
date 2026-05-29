import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/canteen_item.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/glass_card.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.item});

  final CanteenItemModel item;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product details')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          GlassCard(
            padding: EdgeInsets.zero,
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: (item.imageUrl == null || item.imageUrl!.isEmpty)
                  ? Container(
                      color: Colors.white.withValues(alpha: 0.06),
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 34,
                        ),
                      ),
                    )
                  : CachedNetworkImage(
                      imageUrl: item.imageUrl!,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(item.category),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(item.description),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      '${item.price}₸',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () {
                        context.read<CartProvider>().add(item);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${item.title} added to cart'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.shopping_cart_rounded),
                      label: const Text('Add to cart'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
