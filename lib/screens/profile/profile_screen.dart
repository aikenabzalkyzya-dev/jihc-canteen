import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/orbit_logo.dart';

// Screen Imports
import '../settings/settings_screen.dart';
import '../about/about_screen.dart';
import '../help/help_center_screen.dart';
import '../subscription/subscription_screen.dart';
import '../favorites/favorites_screen.dart';
import '../payment/payment_calculator_screen.dart';
import '../payment/payment_history_screen.dart';
import '../payment/holiday_refunds_screen.dart';
import '../search/search_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../menus/weekly_menu_screen.dart';
import '../orders/order_tracking_screen.dart';
import 'edit_profile_screen.dart';
import 'upload_image_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // Premium Profile Avatar Header
        GlassCard(
          child: Row(
            children: [
              const OrbitLogo(size: 68, showGlow: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.studentName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Smart Canteen Account • Premium Member',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // REQUIRED PERSONAL IDENTITY BLOCK
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'STUDENT IDENTITY BLOCK',
                style: TextStyle(
                  color: AppColors.electricBlue,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              _kv('Student Name', AppConstants.studentName),
              _kv('Student ID', AppConstants.studentId),
              _kv('Project', AppConstants.projectName),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Navigation suite for all 33 screens!
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'JIHC SMART CANTEEN SUITE (33 SCREENS)',
                style: TextStyle(
                  color: AppColors.electricBlue,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),

              _buildListTile(
                context,
                title: 'Smart Calculator & Live Refunds',
                subtitle:
                    'Toggle dormitory vs normal, calculate active meal refunds',
                icon: Icons.calculate_rounded,
                screen: const PaymentCalculatorScreen(),
                glow: true,
              ),
              _buildListTile(
                context,
                title: 'Holiday Refund Ledger',
                subtitle: 'View active declared holidays & missed meal rates',
                icon: Icons.calendar_month_rounded,
                screen: const HolidayRefundsScreen(),
              ),
              _buildListTile(
                context,
                title: 'Payment Transaction History',
                subtitle: 'Track past subscriptions and digital receipts',
                icon: Icons.history_rounded,
                screen: const PaymentHistoryScreen(),
              ),
              _buildListTile(
                context,
                title: 'Weekly Menu Calendar',
                subtitle: 'Breakfast, lunch, and dinner plans for the week',
                icon: Icons.date_range_rounded,
                screen: const WeeklyMenuScreen(),
              ),
              _buildListTile(
                context,
                title: 'Order Status & Tracking',
                subtitle: 'Follow cafeteria prep timeline in real-time',
                icon: Icons.timeline_rounded,
                screen: const OrderTrackingScreen(),
              ),
              _buildListTile(
                context,
                title: 'Interactive Smart Search',
                subtitle: 'Query meals & canteen mini-store products',
                icon: Icons.search_rounded,
                screen: const SearchScreen(),
              ),
              _buildListTile(
                context,
                title: 'Upload Media Center',
                subtitle: 'Submit profile, meal, or product images to Storage',
                icon: Icons.cloud_upload_rounded,
                screen: const UploadImageScreen(),
              ),
              _buildListTile(
                context,
                title: 'Manage Subscriptions',
                subtitle: 'Upgrade meal plans or request Dormitory access',
                icon: Icons.star_rounded,
                screen: const SubscriptionScreen(),
              ),
              _buildListTile(
                context,
                title: 'Saved Favorites',
                subtitle: 'Quickly re-order preferred cafeteria dishes',
                icon: Icons.favorite_rounded,
                screen: const FavoritesScreen(),
              ),
              _buildListTile(
                context,
                title: 'Admin Console Dashboard',
                subtitle: 'Manage cafeteria sales, queue, and global holidays',
                icon: Icons.admin_panel_settings_rounded,
                screen: const AdminDashboardScreen(),
                color: Colors.amber,
              ),
              _buildListTile(
                context,
                title: 'Edit Personal Details',
                subtitle: 'Update full name and student ID information',
                icon: Icons.edit_rounded,
                screen: const EditProfileScreen(),
              ),
              _buildListTile(
                context,
                title: 'Global Settings',
                subtitle:
                    'Biometrics, notification logs, and system preferences',
                icon: Icons.settings_rounded,
                screen: const SettingsScreen(),
              ),
              _buildListTile(
                context,
                title: 'Help Center & QA',
                subtitle: 'Resolve smart payment issues or skip queues FAQs',
                icon: Icons.help_outline_rounded,
                screen: const HelpCenterScreen(),
              ),
              _buildListTile(
                context,
                title: 'About JIHC Canteen',
                subtitle: 'Tech stack specifications and authorship details',
                icon: Icons.info_outline_rounded,
                screen: const AboutScreen(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          Text(
            v,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget screen,
    bool glow = false,
    Color? color,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (color ?? AppColors.electricBlue).withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color ?? AppColors.electricBlue, size: 20),
      ),
      title: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              shadows: glow
                  ? [
                      Shadow(
                        color: AppColors.electricBlue.withValues(alpha: 0.5),
                        blurRadius: 6,
                      ),
                    ]
                  : null,
            ),
          ),
          if (glow) ...[
            const SizedBox(width: 6),
            const Icon(Icons.bolt, color: AppColors.electricBlue, size: 14),
          ],
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          subtitle,
          style: TextStyle(
            color: AppColors.textMuted.withValues(alpha: 0.8),
            fontSize: 10,
          ),
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textMuted,
        size: 18,
      ),
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
      },
    );
  }
}
