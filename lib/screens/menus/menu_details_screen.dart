import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../models/menu_item.dart';
import '../../widgets/glass_card.dart';

class MenuDetailsScreen extends StatelessWidget {
  const MenuDetailsScreen({super.key, required this.item});

  final MenuItemModel item;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Food details')),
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
                const SizedBox(height: 8),
                Text(item.description),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Chip(
                      label: Text(item.category),
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                    ),
                    const Spacer(),
                    Text(
                      '${item.price}₸',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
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
