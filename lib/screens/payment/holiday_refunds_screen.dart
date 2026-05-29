import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../widgets/glass_card.dart';

class HolidayRefundsScreen extends StatelessWidget {
  const HolidayRefundsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Official college holidays
    final holidays = [
      {
        'title': 'Constitution Day',
        'date': 'May 1, 2026',
        'refund': '1,500₸',
        'desc': 'Official national holiday. Cafeteria services suspended.',
      },
      {
        'title': 'Defender of the Fatherland',
        'date': 'May 7, 2026',
        'refund': '1,500₸',
        'desc': 'Official college holiday. All campus services closed.',
      },
      {
        'title': 'Victory Day',
        'date': 'May 9, 2026',
        'refund': '1,500₸',
        'desc': 'National celebration. Meal plans automatically recalculated.',
      },
      {
        'title': 'Capital Day',
        'date': 'July 6, 2026',
        'refund': '1,500₸',
        'desc': 'Recalculation will be applied to July subscription fee.',
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Holiday Refunds')),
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
              // Banner Card describing rules
              GlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.electricBlue,
                          size: 24,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Refund Policy Rules',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'JIHC Smart Canteen automatically recalculates your subscription whenever college holidays occur or if you miss meal periods. The refund rates are applied as follows:',
                      style: TextStyle(
                        color: AppColors.textMuted.withValues(alpha: 0.9),
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildRuleTally(
                      label: 'College declared holidays',
                      rate: '1,500₸ / Day',
                    ),
                    const SizedBox(height: 8),
                    _buildRuleTally(
                      label: 'Student absence / missed days',
                      rate: '1,200₸ / Day',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'COLLEGE DECLARED HOLIDAYS',
                style: TextStyle(
                  color: AppColors.electricBlue,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: holidays.length,
                itemBuilder: (context, index) {
                  final h = holidays[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.electricBlue.withValues(
                                alpha: 0.1,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.calendar_today_rounded,
                              color: AppColors.electricBlue,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      h['title']!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '+${h['refund']!}',
                                      style: const TextStyle(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  h['date']!,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  h['desc']!,
                                  style: TextStyle(
                                    color: AppColors.textMuted.withValues(
                                      alpha: 0.8,
                                    ),
                                    fontSize: 10.5,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRuleTally({required String label, required String rate}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        Text(
          rate,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
