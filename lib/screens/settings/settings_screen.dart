import 'package:flutter/material.dart';

import '../../widgets/glass_card.dart';
import '../about/about_screen.dart';
import '../favorites/favorites_screen.dart';
import '../help/help_center_screen.dart';
import '../notifications/notifications_screen.dart';
import '../subscription/subscription_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          GlassCard(
            child: Column(
              children: [
                _tile(
                  context,
                  icon: Icons.card_membership_rounded,
                  title: 'Subscription',
                  page: const SubscriptionScreen(),
                ),
                _tile(
                  context,
                  icon: Icons.notifications_rounded,
                  title: 'Notifications',
                  page: const NotificationsScreen(),
                ),
                _tile(
                  context,
                  icon: Icons.star_rounded,
                  title: 'Favorites',
                  page: const FavoritesScreen(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              children: [
                _tile(
                  context,
                  icon: Icons.info_rounded,
                  title: 'About',
                  page: const AboutScreen(),
                ),
                _tile(
                  context,
                  icon: Icons.help_center_rounded,
                  title: 'Help Center',
                  page: const HelpCenterScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget page,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => page)),
    );
  }
}
