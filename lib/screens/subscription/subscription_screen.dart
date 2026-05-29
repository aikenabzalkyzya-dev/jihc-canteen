import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/subscription_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/subscription_repository.dart';
import '../../widgets/async_state_widgets.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/orbit_logo.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid;
    if (uid == null) return const EmptyState(message: 'Please login again.');

    final repo = SubscriptionRepository();
    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: StreamBuilder<SubscriptionModel?>(
        stream: repo.streamForUser(uid),
        builder: (context, snap) {
          if (snap.hasError) {
            return const ErrorState(message: 'Something went wrong 😢');
          }
          if (!snap.hasData) {
            return const LoadingState(message: 'Loading subscription...');
          }

          final sub = snap.data;
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              GlassCard(
                child: Row(
                  children: [
                    const OrbitLogo(size: 54, showGlow: true),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Monthly food subscription',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sub == null
                                ? 'No active subscription'
                                : '${sub.currentPlan} • ${sub.mealsLeft} meals left',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _PlanCard(
                title: 'Basic',
                price: 5000,
                meals: 20,
                onSelect: () => _selectPlan(context, uid, 'Basic', 20),
              ),
              const SizedBox(height: 12),
              _PlanCard(
                title: 'Standard',
                price: 8000,
                meals: 35,
                onSelect: () => _selectPlan(context, uid, 'Standard', 35),
              ),
              const SizedBox(height: 12),
              _PlanCard(
                title: 'Premium',
                price: 12000,
                meals: 55,
                onSelect: () => _selectPlan(context, uid, 'Premium', 55),
              ),
              const SizedBox(height: 12),
              if (sub != null)
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Active subscription',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 10),
                      Text('Plan: ${sub.currentPlan}'),
                      Text('Meals left: ${sub.mealsLeft}'),
                      Text('Expiry: ${_fmt(sub.expiresAtMillis)}'),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  static String _fmt(int millis) {
    if (millis <= 0) return '-';
    final d = DateTime.fromMillisecondsSinceEpoch(millis);
    return '${d.year}-${_two(d.month)}-${_two(d.day)}';
  }

  static String _two(int x) => x.toString().padLeft(2, '0');

  Future<void> _selectPlan(
    BuildContext context,
    String uid,
    String plan,
    int meals,
  ) async {
    final repo = SubscriptionRepository();
    final expires = DateTime.now()
        .add(const Duration(days: 30))
        .millisecondsSinceEpoch;
    await repo.setPlan(
      uid: uid,
      plan: plan,
      mealsLeft: meals,
      expiresAtMillis: expires,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$plan activated ✅')));
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.meals,
    required this.onSelect,
  });

  final String title;
  final int price;
  final int meals;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text('$price₸ / month • $meals meals'),
              ],
            ),
          ),
          FilledButton(onPressed: onSelect, child: const Text('Choose')),
        ],
      ),
    );
  }
}
