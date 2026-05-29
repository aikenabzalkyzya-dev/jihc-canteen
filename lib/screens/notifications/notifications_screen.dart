import 'package:flutter/material.dart';

import '../../models/notification_model.dart';
import '../../services/notification_repository.dart';
import '../../widgets/async_state_widgets.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/orbit_logo.dart';
import '../../widgets/skeleton_list.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = NotificationRepository();
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            OrbitLogo(size: 30, showGlow: false),
            SizedBox(width: 10),
            Text('Notifications'),
          ],
        ),
      ),
      body: StreamBuilder<List<NotificationModel>>(
        stream: repo.streamAll(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const ErrorState(message: 'Something went wrong 😢');
          }
          if (!snap.hasData) {
            return const SkeletonList();
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const EmptyState(message: 'No notifications yet 🔔');
          }

          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final n = list[i];
              return GlassCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    n.title,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  subtitle: Text(n.body),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
