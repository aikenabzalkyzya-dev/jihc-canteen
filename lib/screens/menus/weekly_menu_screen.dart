import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../widgets/glass_card.dart';

class WeeklyMenuScreen extends StatefulWidget {
  const WeeklyMenuScreen({super.key});

  @override
  State<WeeklyMenuScreen> createState() => _WeeklyMenuScreenState();
}

class _WeeklyMenuScreenState extends State<WeeklyMenuScreen> {
  int _selectedDayIndex = 0;

  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final Map<int, List<Map<String, String>>> _menuData = {
    0: [
      {
        'period': 'BREAKFAST 🌅',
        'title': 'Kasha & Buttered Toast',
        'calories': '320 kcal',
        'price': '850₸',
      },
      {
        'period': 'LUNCH ☀️',
        'title': 'Chicken Legs & Steamed Rice',
        'calories': '650 kcal',
        'price': '1,450₸',
      },
      {
        'period': 'DINNER 🌙',
        'title': 'Classic Bolognese Pasta',
        'calories': '510 kcal',
        'price': '1,200₸',
      },
    ],
    1: [
      {
        'period': 'BREAKFAST 🌅',
        'title': 'Scrambled Eggs & Hot Tea',
        'calories': '290 kcal',
        'price': '800₸',
      },
      {
        'period': 'LUNCH ☀️',
        'title': 'Beef Goulash & Creamy Mash',
        'calories': '720 kcal',
        'price': '1,600₸',
      },
      {
        'period': 'DINNER 🌙',
        'title': 'Pan-Seared Salmon & Greens',
        'calories': '450 kcal',
        'price': '1,500₸',
      },
    ],
    2: [
      {
        'period': 'BREAKFAST 🌅',
        'title': 'Oatmeal & Wild Berries',
        'calories': '280 kcal',
        'price': '750₸',
      },
      {
        'period': 'LUNCH ☀️',
        'title': 'Baked Lasagna & Garlic Bread',
        'calories': '680 kcal',
        'price': '1,500₸',
      },
      {
        'period': 'DINNER 🌙',
        'title': 'Turkey Cutlets & Quinoa',
        'calories': '420 kcal',
        'price': '1,100₸',
      },
    ],
    3: [
      {
        'period': 'BREAKFAST 🌅',
        'title': 'Pancakes with Maple Syrup',
        'calories': '350 kcal',
        'price': '900₸',
      },
      {
        'period': 'LUNCH ☀️',
        'title': 'Traditional Borscht & Bread',
        'calories': '590 kcal',
        'price': '1,200₸',
      },
      {
        'period': 'DINNER 🌙',
        'title': 'Baked Potatoes & Broccoli',
        'calories': '380 kcal',
        'price': '950₸',
      },
    ],
    4: [
      {
        'period': 'BREAKFAST 🌅',
        'title': 'French Toast & Fresh Fruit',
        'calories': '340 kcal',
        'price': '850₸',
      },
      {
        'period': 'LUNCH ☀️',
        'title': 'Grilled Chicken breast & Salad',
        'calories': '610 kcal',
        'price': '1,350₸',
      },
      {
        'period': 'DINNER 🌙',
        'title': 'Beef Cutlets & Buckwheat',
        'calories': '480 kcal',
        'price': '1,150₸',
      },
    ],
    5: [
      {
        'period': 'BREAKFAST 🌅',
        'title': 'Cottage Cheese Pancakes',
        'calories': '310 kcal',
        'price': '800₸',
      },
      {
        'period': 'LUNCH ☀️',
        'title': 'Beef Steak & Potato Wedges',
        'calories': '820 kcal',
        'price': '1,900₸',
      },
      {
        'period': 'DINNER 🌙',
        'title': 'Seafood Risotto',
        'calories': '530 kcal',
        'price': '1,650₸',
      },
    ],
    6: [
      {
        'period': 'BREAKFAST 🌅',
        'title': 'Fried Eggs & Sausages',
        'calories': '380 kcal',
        'price': '950₸',
      },
      {
        'period': 'LUNCH ☀️',
        'title': 'Roasted Chicken & Roast Veg',
        'calories': '690 kcal',
        'price': '1,550₸',
      },
      {
        'period': 'DINNER 🌙',
        'title': 'Cheese Pizza Slice & Salad',
        'calories': '490 kcal',
        'price': '1,100₸',
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    final dailyMeals = _menuData[_selectedDayIndex] ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Menu')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.3,
            colors: [Color(0xFF0C1424), AppColors.bg],
          ),
        ),
        child: Column(
          children: [
            // Calendar Days List
            Container(
              height: 80,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _days.length,
                itemBuilder: (context, index) {
                  final isSelected = index == _selectedDayIndex;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: InkWell(
                      onTap: () => setState(() => _selectedDayIndex = index),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 58,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.electricBlue
                              : Colors.white.withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.electricBlue
                                : Colors.white.withValues(alpha: 0.08),
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _days[index],
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textMuted,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // Daily meals
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: dailyMeals.length,
                itemBuilder: (context, index) {
                  final meal = dailyMeals[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  meal['period']!,
                                  style: const TextStyle(
                                    color: AppColors.electricBlue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  meal['title']!,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.bolt,
                                      size: 12,
                                      color: AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      meal['calories']!,
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Text(
                            meal['price']!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
