import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order_model.dart';
import '../../models/order_status.dart';
import '../../providers/auth_provider.dart';
import '../../services/order_repository.dart';
import '../../utils/app_colors.dart';
import '../../widgets/async_state_widgets.dart';
import '../../widgets/glass_card.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, this.orderId});

  final String? orderId;

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid;
    final repo = OrderRepository();
    final stream = _resolveOrderStream(repo: repo, uid: uid);

    return Scaffold(
      appBar: AppBar(title: const Text('Order Tracking')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.3,
            colors: [Color(0xFF0C1424), AppColors.bg],
          ),
        ),
        child: StreamBuilder<OrderModel?>(
          stream: stream,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting &&
                !snap.hasData) {
              return const LoadingState(message: 'Loading tracking status...');
            }

            final order = snap.data;
            final steps = _buildTimeline(order);
            final displayOrderId = order?.id ?? orderId ?? 'ORDER-990812-JIHC';

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.qr_code_2_rounded,
                          size: 48,
                          color: AppColors.electricBlue,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayOrderId,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Scan QR at the checkout counter to collect',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'LIVE WORKFLOW TIMELINE',
                    style: TextStyle(
                      color: AppColors.electricBlue,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: steps.length,
                    itemBuilder: (context, index) {
                      final s = steps[index];
                      return _TimelineRow(
                        title: s.title,
                        subtitle: s.subtitle,
                        time: s.time,
                        isDone: s.done,
                        isActive: s.active,
                        showLine: index < steps.length - 1,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Stream<OrderModel?> _resolveOrderStream({
    required OrderRepository repo,
    required String? uid,
  }) {
    if (orderId != null && orderId!.isNotEmpty) {
      return repo.streamOrder(orderId!);
    }
    if (uid == null || uid.isEmpty) {
      return Stream<OrderModel?>.value(null);
    }
    return repo
        .streamOrdersForUser(uid, limit: 1)
        .map((list) => list.isEmpty ? null : list.first);
  }

  List<_TimelineStep> _buildTimeline(OrderModel? order) {
    final stage = _statusStage(order?.status);
    return [
      _TimelineStep(
        title: 'Order Placed 🧾',
        subtitle: 'Your transaction was approved and logged',
        time: order == null ? '12:30 PM' : _fmt(order.createdAtMillis),
        done: stage >= 0,
        active: stage == 0,
      ),
      _TimelineStep(
        title: 'Preparing in Kitchen 🍳',
        subtitle: 'Cafeteria staff are preparing your meal',
        time: stage >= 1 ? 'In progress' : 'Pending',
        done: stage > 1,
        active: stage == 1,
      ),
      _TimelineStep(
        title: 'Ready to Collect 🔔',
        subtitle: 'Scan your smart QR code at counter 3',
        time: stage >= 2 ? 'Ready now' : 'Estimated soon',
        done: stage > 2,
        active: stage == 2,
      ),
      _TimelineStep(
        title: 'Completed Meal 🎉',
        subtitle: 'Enjoy your meal in the official student hall',
        time: stage >= 3 ? 'Completed' : 'Waiting',
        done: stage >= 3,
        active: false,
      ),
    ];
  }

  int _statusStage(String? status) {
    switch (OrderStatus.fromRaw(status)) {
      case OrderStatus.placed:
        return 0;
      case OrderStatus.preparing:
        return 1;
      case OrderStatus.ready:
        return 2;
      case OrderStatus.completed:
        return 3;
    }
  }

  String _fmt(int millis) {
    if (millis <= 0) return '12:30 PM';
    final d = DateTime.fromMillisecondsSinceEpoch(millis);
    final hh = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final mm = d.minute.toString().padLeft(2, '0');
    final ap = d.hour >= 12 ? 'PM' : 'AM';
    return '$hh:$mm $ap';
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.isDone,
    required this.isActive,
    required this.showLine,
  });

  final String title;
  final String subtitle;
  final String time;
  final bool isDone;
  final bool isActive;
  final bool showLine;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? AppColors.electricBlue
                    : Colors.white.withValues(alpha: 0.05),
                border: Border.all(
                  color: isDone || isActive
                      ? AppColors.electricBlue
                      : Colors.white.withValues(alpha: 0.15),
                  width: 2,
                ),
                boxShadow: isDone || isActive
                    ? [
                        BoxShadow(
                          color: AppColors.electricBlue.withValues(alpha: 0.6),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
              child: isDone
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            if (showLine)
              Container(
                width: 2,
                height: 60,
                color: isDone
                    ? AppColors.electricBlue
                    : Colors.white.withValues(alpha: 0.1),
              ),
          ],
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isDone || isActive
                        ? Colors.white
                        : AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isDone || isActive
                        ? AppColors.textMuted
                        : AppColors.textMuted.withValues(alpha: 0.5),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  time,
                  style: TextStyle(
                    color: isActive
                        ? AppColors.electricBlue
                        : AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TimelineStep {
  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.done,
    required this.active,
  });

  final String title;
  final String subtitle;
  final String time;
  final bool done;
  final bool active;
}
