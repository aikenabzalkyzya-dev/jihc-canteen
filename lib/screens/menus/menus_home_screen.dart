import 'package:flutter/material.dart';

import '../../widgets/glass_card.dart';
import '../../widgets/orbit_logo.dart';
import 'menu_category_screen.dart';

class MenusHomeScreen extends StatelessWidget {
  const MenusHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 8),
        GlassCard(
          child: Row(
            children: [
              const OrbitLogo(size: 52, showGlow: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Menus',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Breakfast • Lunch • Dinner (real-time)',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _CategoryTile(
          title: 'Breakfast menu',
          subtitle: 'Fresh start, fast pickup',
          icon: Icons.free_breakfast_rounded,
          onTap: () => _go(context, 'breakfast', 'Breakfast'),
        ),
        const SizedBox(height: 12),
        _CategoryTile(
          title: 'Lunch menu',
          subtitle: 'Main meals for your day',
          icon: Icons.lunch_dining_rounded,
          onTap: () => _go(context, 'lunch', 'Lunch'),
        ),
        const SizedBox(height: 12),
        _CategoryTile(
          title: 'Dinner menu',
          subtitle: 'End your day right',
          icon: Icons.dinner_dining_rounded,
          onTap: () => _go(context, 'dinner', 'Dinner'),
        ),
      ],
    );
  }

  void _go(BuildContext context, String category, String title) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MenuCategoryScreen(category: category, title: title),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.white.withValues(alpha: 0.08),
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
