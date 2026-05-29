import 'package:flutter/material.dart';

import '../../widgets/glass_card.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: const [
          GlassCard(
            child: Text(
              'Demo payment screen.\n\nFor the final project, this can be shown as a simulated gateway confirmation.\nOrders are still created in Firestore after checkout.',
              style: TextStyle(height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
