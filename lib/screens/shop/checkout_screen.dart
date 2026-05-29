import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../services/order_repository.dart';
import '../../widgets/async_state_widgets.dart';
import '../../widgets/glass_card.dart';
import '../orders/order_details_screen.dart';
import 'payment_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _placing = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final uid = context.watch<AuthProvider>().uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: cart.isEmpty
          ? const EmptyState(message: 'No items to checkout 🧾')
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Order summary',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 10),
                      ...cart.lines.map(
                        (l) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text('${l.item.title} ×${l.qty}'),
                              ),
                              Text(
                                '${l.lineTotal}₸',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 18),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Total',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                          Text(
                            '${cart.totalPrice}₸',
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (_error != null) ...[
                  GlassCard(
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const PaymentScreen(),
                        ),
                      );
                    },
                    child: const Text('Payment (demo screen)'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _placing
                        ? null
                        : () async {
                            if (uid == null) {
                              setState(() => _error = 'Please login again.');
                              return;
                            }
                            setState(() {
                              _placing = true;
                              _error = null;
                            });
                            try {
                              final repo = OrderRepository();
                              final id = await repo.createOrder(
                                uid: uid,
                                items: cart.toOrderItemModels(),
                                totalPrice: cart.totalPrice,
                              );
                              cart.clear();
                              if (!context.mounted) return;
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      OrderDetailsScreen(orderId: id),
                                ),
                              );
                            } catch (e) {
                              setState(() => _error = formatAsyncError(e));
                            } finally {
                              if (mounted) setState(() => _placing = false);
                            }
                          },
                    child: _placing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Place order'),
                  ),
                ),
              ],
            ),
    );
  }
}
