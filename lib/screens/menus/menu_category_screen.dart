import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../models/menu_item.dart';
import '../../services/menu_repository.dart';
import '../../widgets/async_state_widgets.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/skeleton_list.dart';
import 'menu_details_screen.dart';

class MenuCategoryScreen extends StatelessWidget {
  const MenuCategoryScreen({
    super.key,
    required this.category,
    required this.title,
  });

  final String category;
  final String title;

  @override
  Widget build(BuildContext context) {
    final repo = MenuRepository();
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: StreamBuilder<List<MenuItemModel>>(
        stream: repo.streamByCategory(category),
        builder: (context, snap) {
          if (snap.hasError) {
            return ErrorState(message: formatAsyncError(snap.error));
          }
          if (!snap.hasData) {
            return const SkeletonList();
          }
          final items = snap.data!;
          if (items.isEmpty) {
            return const EmptyState(message: 'No menu items yet 🍽');
          }

          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final m = items[i];
              return GlassCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 54,
                      height: 54,
                      child: (m.imageUrl == null || m.imageUrl!.isEmpty)
                          ? Container(
                              color: Colors.white.withValues(alpha: 0.06),
                              child: const Icon(Icons.restaurant_menu_rounded),
                            )
                          : CachedNetworkImage(
                              imageUrl: m.imageUrl!,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  title: Text(
                    m.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(m.description),
                  trailing: Text(
                    '${m.price}₸',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MenuDetailsScreen(item: m),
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
