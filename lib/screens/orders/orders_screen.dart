import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/order_repository.dart';
import '../../widgets/async_state_widgets.dart';
import '../../widgets/glass_card.dart';
import 'order_details_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid;
    if (uid == null) {
      return const EmptyState(message: 'Please login to see orders.');
    }

    final repo = OrderRepository();
    return StreamBuilder<List<OrderModel>>(
      stream: repo.streamOrdersForUser(uid),
      builder: (context, snap) {
        if (snap.hasError) {
          return ErrorState(message: formatAsyncError(snap.error));
        }
        if (!snap.hasData) {
          return const LoadingState(message: 'Loading your orders...');
        }
        final orders = snap.data!;
        if (orders.isEmpty) {
          return const EmptyState(message: 'No orders yet 🍽');
        }

        return ListView.separated(
          padding: const EdgeInsets.all(18),
          itemCount: orders.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final o = orders[i];
            return GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Order #${(o.id.length >= 6 ? o.id.substring(0, 6) : o.id).toUpperCase()}',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                subtitle: Text('${o.items.length} items • ${o.totalPrice}₸'),
                trailing: Chip(
                  label: Text(o.status),
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => OrderDetailsScreen(orderId: o.id),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
