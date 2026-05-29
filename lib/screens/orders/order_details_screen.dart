import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order_model.dart';
import '../../models/order_status.dart';
import '../../providers/auth_provider.dart';
import '../../services/order_repository.dart';
import '../../widgets/async_state_widgets.dart';
import '../../widgets/glass_card.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid;
    final repo = OrderRepository();

    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: StreamBuilder<OrderModel?>(
        stream: repo.streamOrder(orderId),
        builder: (context, snap) {
          if (snap.hasError) {
            return ErrorState(message: formatAsyncError(snap.error));
          }
          if (!snap.hasData) {
            return const LoadingState(message: 'Loading order...');
          }
          final order = snap.data;
          if (order == null) {
            return const EmptyState(message: 'Order not found.');
          }
          if (uid != null && order.uid != uid) {
            return const ErrorState(message: 'Access denied.');
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${(order.id.length >= 6 ? order.id.substring(0, 6) : order.id).toUpperCase()}',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text(
                          'Status: ',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Chip(
                          label: Text(order.status),
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                        ),
                        const Spacer(),
                        Text(
                          '${order.totalPrice}₸',
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Items',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 10),
                    ...order.items.map((e) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(child: Text('${e.title} ×${e.qty}')),
                            Text(
                              '${e.price}₸',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (order.statusEnum != OrderStatus.completed) ...[
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Actions',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed:
                                  order.statusEnum == OrderStatus.preparing
                                  ? () async {
                                      await repo.cancelOrder(order.id);
                                      if (!context.mounted) return;
                                      Navigator.of(context).pop();
                                    }
                                  : null,
                              child: const Text('Cancel (delete)'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              onPressed: order.statusEnum == OrderStatus.ready
                                  ? () async {
                                      await repo.updateStatus(
                                        orderId: order.id,
                                        status: OrderStatus.completed,
                                      );
                                    }
                                  : null,
                              child: const Text('Mark completed'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
