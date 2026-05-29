import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../providers/payment_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/orbit_logo.dart';

class PaymentCalculatorScreen extends StatelessWidget {
  const PaymentCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final payment = context.watch<PaymentProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Calculator')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.3,
            colors: [Color(0xFF1B120A), AppColors.bg],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const OrbitLogo(size: 46, showGlow: true),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'JIHC SMART SYSTEM',
                          style: TextStyle(
                            color: AppColors.electricBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Live Refund Calculation',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatMonth(payment.billingMonth),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Student Type Switcher Card
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'STUDENT CLASSIFICATION',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMuted,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSelectorTile(
                            context: context,
                            title: 'Normal Student',
                            subtitle: 'Mon-Fri meals\n68,000₸/mo',
                            isSelected:
                                payment.studentType == StudentType.normal,
                            onTap: () =>
                                payment.setStudentType(StudentType.normal),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSelectorTile(
                            context: context,
                            title: 'Dormitory',
                            subtitle: 'Mon-Sun meals\n78,000₸/mo',
                            isSelected:
                                payment.studentType == StudentType.dormitory,
                            onTap: () =>
                                payment.setStudentType(StudentType.dormitory),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Live Calculation Card (The main required card)
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'FINANCIAL INVOICE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textMuted,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.electricBlue.withValues(
                              alpha: 0.15,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.electricBlue.withValues(
                                alpha: 0.3,
                              ),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            payment.status == PaymentStatus.paid
                                ? 'PAID'
                                : 'PENDING',
                            style: const TextStyle(
                              color: AppColors.electricBlue,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildCalcRow(
                      label: 'Current Monthly Payment',
                      value: '${payment.basePayment.toStringAsFixed(0)}₸',
                      isHighlight: false,
                    ),
                    const SizedBox(height: 12),
                    _buildCalcRow(
                      label: 'Daily meal rate',
                      value: '${payment.dailyMealRate.toStringAsFixed(0)}₸',
                      isHighlight: false,
                    ),
                    const SizedBox(height: 12),
                    _buildCalcRow(
                      label: payment.studentType == StudentType.normal
                          ? 'Weekend days excluded'
                          : 'Weekend days included',
                      value: '${payment.weekendsInMonth} days',
                      isHighlight: false,
                    ),
                    const SizedBox(height: 12),
                    _buildCalcRow(
                      label:
                          'Holiday refund (${payment.effectiveHolidaysCount} days)',
                      value: '-${payment.holidayRefund.toStringAsFixed(0)}₸',
                      color: AppColors.danger,
                      isHighlight: false,
                    ),
                    const SizedBox(height: 12),
                    _buildCalcRow(
                      label:
                          'Missed day refund (${payment.effectiveSkippedDaysCount} days)',
                      value: '-${payment.skippedRefund.toStringAsFixed(0)}₸',
                      color: AppColors.danger,
                      isHighlight: false,
                    ),
                    const Divider(color: Colors.white10, height: 24),
                    _buildCalcRow(
                      label: 'Final Payable Amount',
                      value:
                          '${payment.finalPayableAmount.toStringAsFixed(0)}₸',
                      isHighlight: true,
                      color: AppColors.electricBlue,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Interactive adjusters (Holidays & Skipped Days)
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ADJUST RECALCULATION CONSTANTS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMuted,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildAdjusterRow(
                      title: 'College declared holidays',
                      value: payment.holidaysCount,
                      max: payment.totalMealDays,
                      onChanged: (val) => payment.setHolidaysCount(val),
                    ),
                    const SizedBox(height: 20),
                    _buildAdjusterRow(
                      title: 'Absent/missed meal days',
                      value: payment.skippedDaysCount,
                      max: payment.maxSkippedDays,
                      onChanged: (val) => payment.setSkippedDaysCount(val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // FL CHART Card (Futuristic Visualization)
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FUTURISTIC REFUND BREAKDOWN',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMuted,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 160,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 4,
                          centerSpaceRadius: 40,
                          sections: [
                            PieChartSectionData(
                              value: payment.finalPayableAmount,
                              color: AppColors.electricBlue,
                              title: 'Final',
                              radius: 20,
                              titleStyle: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            PieChartSectionData(
                              value: payment.holidayRefund,
                              color: AppColors.danger,
                              title: 'Holidays',
                              radius: 18,
                              titleStyle: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            PieChartSectionData(
                              value: payment.skippedRefund,
                              color: Colors.amber,
                              title: 'Absences',
                              radius: 18,
                              titleStyle: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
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

              // Extra counters card
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildCounterMetric(
                        label: 'Total Meal Days',
                        value: '${payment.totalMealDays} days',
                        icon: Icons.calendar_month_outlined,
                      ),
                    ),
                    Container(width: 1, height: 40, color: Colors.white10),
                    Expanded(
                      child: _buildCounterMetric(
                        label: 'Remaining Meals',
                        value: '${payment.mealsRemaining} Left',
                        icon: Icons.restaurant_menu_rounded,
                        color: AppColors.electricBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.electricBlue.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.electricBlue
                : Colors.white.withValues(alpha: 0.08),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: isSelected
                      ? AppColors.electricBlue
                      : AppColors.textMuted,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: isSelected ? Colors.white : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? AppColors.text : AppColors.textMuted,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalcRow({
    required String label,
    required String value,
    Color? color,
    required bool isHighlight,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: isHighlight ? Colors.white : AppColors.textMuted,
              fontWeight: isHighlight ? FontWeight.w800 : FontWeight.normal,
              fontSize: isHighlight ? 14 : 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: TextStyle(
            color: color ?? Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: isHighlight ? 18 : 14,
            shadows: isHighlight
                ? [
                    Shadow(
                      color: AppColors.electricBlue.withValues(alpha: 0.6),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildAdjusterRow({
    required String title,
    required int value,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Allowed range: 0-$max days',
                style: TextStyle(
                  color: AppColors.textMuted.withValues(alpha: 0.7),
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            IconButton.filledTonal(
              onPressed: value > 0 ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove, size: 16),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.05),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '$value',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 10),
            IconButton.filledTonal(
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add, size: 16),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.electricBlue.withValues(alpha: 0.2),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCounterMetric({
    required String label,
    required String value,
    required IconData icon,
    Color? color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color ?? AppColors.textMuted, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 9),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  color: color ?? Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatMonth(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year} billing month';
  }
}
