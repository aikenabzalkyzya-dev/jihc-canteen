import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/payment_history_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/payment_history_repository.dart';
import '../../utils/app_colors.dart';
import '../../widgets/async_state_widgets.dart';
import '../../widgets/glass_card.dart';

class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid;
    final repo = PaymentHistoryRepository();

    return Scaffold(
      appBar: AppBar(title: const Text('Payment History')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.3,
            colors: [Color(0xFF0C1424), AppColors.bg],
          ),
        ),
        child: uid == null
            ? _buildHistoryList(_demoHistory)
            : StreamBuilder<List<PaymentHistoryModel>>(
                stream: repo.streamForUser(uid),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting &&
                      !snap.hasData) {
                    return const LoadingState(
                      message: 'Loading payment history...',
                    );
                  }
                  if (snap.hasError) {
                    // Keep the screen functional even when backend is unavailable.
                    return _buildHistoryList(_demoHistory);
                  }
                  final docs = snap.data ?? const <PaymentHistoryModel>[];
                  if (docs.isEmpty) {
                    return _buildHistoryList(_demoHistory);
                  }
                  final rows = docs
                      .map(_PaymentHistoryTileData.fromModel)
                      .toList();
                  return _buildHistoryList(rows);
                },
              ),
      ),
    );
  }

  Widget _buildHistoryList(List<_PaymentHistoryTileData> history) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final tx = history[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tx.type,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      tx.amount,
                      style: const TextStyle(
                        color: AppColors.electricBlue,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white10, height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildTxDetail(label: 'Date', value: tx.date),
                    _buildTxDetail(label: 'Reference', value: tx.reference),
                    _buildTxDetail(
                      label: 'Status',
                      value: tx.status,
                      color: AppColors.success,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.02),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Base Fee: ${tx.base}  •  Recalculation Refund: ${tx.refund}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                      const Icon(
                        Icons.receipt_rounded,
                        size: 14,
                        color: AppColors.electricBlue,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _money(num value, {bool withMinus = false}) {
    final text = value.toStringAsFixed(0);
    final sign = withMinus ? '-' : '';
    return '$sign$text₸';
  }

  static String _dateLabel(int millis) {
    if (millis <= 0) return '-';
    final d = DateTime.fromMillisecondsSinceEpoch(millis);
    final months = <int, String>{
      1: 'Jan',
      2: 'Feb',
      3: 'Mar',
      4: 'Apr',
      5: 'May',
      6: 'Jun',
      7: 'Jul',
      8: 'Aug',
      9: 'Sep',
      10: 'Oct',
      11: 'Nov',
      12: 'Dec',
    };
    return '${months[d.month] ?? d.month} ${d.day}, ${d.year}';
  }

  static final List<_PaymentHistoryTileData> _demoHistory = [
    const _PaymentHistoryTileData(
      title: 'May Subscription',
      type: 'Dormitory Plan',
      amount: '63,500₸',
      base: '78,000₸',
      refund: '-14,500₸',
      date: 'May 1, 2026',
      status: 'Completed',
      reference: 'REF-2026-990812',
    ),
    const _PaymentHistoryTileData(
      title: 'April Subscription',
      type: 'Dormitory Plan',
      amount: '72,000₸',
      base: '78,000₸',
      refund: '-6,000₸',
      date: 'April 1, 2026',
      status: 'Completed',
      reference: 'REF-2026-948831',
    ),
    const _PaymentHistoryTileData(
      title: 'March Subscription',
      type: 'Dormitory Plan',
      amount: '75,000₸',
      base: '78,000₸',
      refund: '-3,000₸',
      date: 'March 1, 2026',
      status: 'Completed',
      reference: 'REF-2026-912239',
    ),
    const _PaymentHistoryTileData(
      title: 'February Subscription',
      type: 'Normal Student Plan',
      amount: '65,000₸',
      base: '68,000₸',
      refund: '-3,000₸',
      date: 'February 1, 2026',
      status: 'Completed',
      reference: 'REF-2026-880092',
    ),
  ];

  static _PaymentHistoryTileData _fromModel(PaymentHistoryModel model) {
    return _PaymentHistoryTileData(
      title: 'Subscription',
      type: model.planType,
      amount: _money(model.amount),
      base: _money(model.baseAmount),
      refund: _money(model.refundApplied, withMinus: true),
      date: _dateLabel(model.dateMillis),
      status: model.status,
      reference: model.reference.isEmpty ? model.id : model.reference,
    );
  }

  Widget _buildTxDetail({
    required String label,
    required String value,
    Color? color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 9),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            color: color ?? Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _PaymentHistoryTileData {
  const _PaymentHistoryTileData({
    required this.title,
    required this.type,
    required this.amount,
    required this.base,
    required this.refund,
    required this.date,
    required this.status,
    required this.reference,
  });

  final String title;
  final String type;
  final String amount;
  final String base;
  final String refund;
  final String date;
  final String status;
  final String reference;

  static _PaymentHistoryTileData fromModel(PaymentHistoryModel model) {
    return PaymentHistoryScreen._fromModel(model);
  }
}
