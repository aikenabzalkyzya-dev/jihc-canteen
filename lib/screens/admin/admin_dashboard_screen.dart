import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/payment_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_colors.dart';
import '../../widgets/glass_card.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAdmin) {
      return const _AdminAccessDeniedScreen();
    }

    final payment = context.watch<PaymentProvider>();

    // Sales metrics
    final stats = [
      {
        'label': 'Today\'s Sales',
        'value': '145,200₸',
        'icon': Icons.insights_rounded,
        'color': AppColors.electricBlue,
      },
      {
        'label': 'Pending Orders',
        'value': '14 Queue',
        'icon': Icons.hourglass_empty_rounded,
        'color': Colors.amber,
      },
      {
        'label': 'Active Subscriptions',
        'value': '248 Users',
        'icon': Icons.people_outline_rounded,
        'color': AppColors.success,
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Console')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.3,
            colors: [Color(0xFF0C1424), AppColors.bg],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Admin
              const Text(
                'JIHC SMART SYSTEM CONTROL',
                style: TextStyle(
                  color: AppColors.electricBlue,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Cafeteria Analytics',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 20),

              // Horizontal metrics grid
              Row(
                children: stats.map((st) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GlassCard(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              st['icon'] as IconData,
                              color: st['color'] as Color,
                              size: 22,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              st['label'] as String,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 8.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              st['value'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // Dynamic charts (fl_chart)
              GlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DAILY TRANSACTION VOLUME',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMuted,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 150,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(show: false),
                          titlesData: FlTitlesData(show: false),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: const [
                                FlSpot(0, 3),
                                FlSpot(1, 1),
                                FlSpot(2, 4),
                                FlSpot(3, 3),
                                FlSpot(4, 7),
                                FlSpot(5, 5),
                                FlSpot(6, 8),
                              ],
                              isCurved: true,
                              color: AppColors.electricBlue,
                              barWidth: 3,
                              isStrokeCapRound: true,
                              dotData: FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppColors.electricBlue.withValues(
                                  alpha: 0.15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Declaration center (Declarative control of holidays!)
              GlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DECLARATIVE OPERATION CENTRE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMuted,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Declaring official college holidays automatically triggers real-time refund calculations and adjusts base fees for all subscribed student accounts.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                    const Divider(color: Colors.white10, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Global declared holidays',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Currently active: ${payment.holidaysCount} days',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton.filledTonal(
                              onPressed: payment.holidaysCount > 0
                                  ? () => payment.setHolidaysCount(
                                      payment.holidaysCount - 1,
                                    )
                                  : null,
                              icon: const Icon(Icons.remove, size: 16),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              onPressed: payment.holidaysCount < 20
                                  ? () => payment.setHolidaysCount(
                                      payment.holidaysCount + 1,
                                    )
                                  : null,
                              icon: const Icon(Icons.add, size: 16),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'Author: ${AppConstants.studentName}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminAccessDeniedScreen extends StatelessWidget {
  const _AdminAccessDeniedScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Console')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.textMuted,
                  size: 34,
                ),
                SizedBox(height: 12),
                Text(
                  'Admin access required',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                ),
                SizedBox(height: 8),
                Text(
                  'This dashboard is restricted to admin accounts only.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
