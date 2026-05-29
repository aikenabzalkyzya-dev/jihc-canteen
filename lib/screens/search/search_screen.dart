import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../widgets/glass_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  String _selectedCategory = 'ALL';

  final List<Map<String, String>> _items = [
    {
      'title': 'Kasha',
      'category': 'ASHANA',
      'type': 'Breakfast 🌅',
      'price': '850₸',
    },
    {
      'title': 'Buttered Toast',
      'category': 'ASHANA',
      'type': 'Breakfast 🌅',
      'price': '350₸',
    },
    {
      'title': 'Chicken legs',
      'category': 'ASHANA',
      'type': 'Lunch ☀️',
      'price': '1,450₸',
    },
    {
      'title': 'Rice Bowl',
      'category': 'ASHANA',
      'type': 'Lunch ☀️',
      'price': '600₸',
    },
    {
      'title': 'Classic Pasta',
      'category': 'ASHANA',
      'type': 'Dinner 🌙',
      'price': '1,200₸',
    },
    {
      'title': 'Juice',
      'category': 'ASHANA',
      'type': 'Dinner 🌙',
      'price': '400₸',
    },
    {
      'title': 'Coca-Cola 0.5L',
      'category': 'CANTEEN',
      'type': 'Drinks 🥤',
      'price': '450₸',
    },
    {
      'title': 'Mint Orbit Gum',
      'category': 'CANTEEN',
      'type': 'Snacks 🍬',
      'price': '200₸',
    },
    {
      'title': 'Premium Chocolate',
      'category': 'CANTEEN',
      'type': 'Snacks 🍬',
      'price': '650₸',
    },
    {
      'title': 'Capuccino Coffee',
      'category': 'CANTEEN',
      'type': 'Drinks 🥤',
      'price': '900₸',
    },
    {
      'title': 'Lays Chips',
      'category': 'CANTEEN',
      'type': 'Snacks 🍬',
      'price': '800₸',
    },
    {
      'title': 'Still Water 1L',
      'category': 'CANTEEN',
      'type': 'Drinks 🥤',
      'price': '300₸',
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Perform search filtering
    final results = _items.where((item) {
      final matchesQuery = item['title']!.toLowerCase().contains(
        _query.toLowerCase(),
      );
      final matchesCategory =
          _selectedCategory == 'ALL' || item['category'] == _selectedCategory;
      return matchesQuery && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Search')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.3,
            colors: [Color(0xFF0C1424), AppColors.bg],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Query Input
              TextField(
                onChanged: (val) => setState(() => _query = val),
                decoration: InputDecoration(
                  hintText: 'Search meals & shop items...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: () => setState(() => _query = ''),
                          icon: const Icon(
                            Icons.clear_rounded,
                            color: AppColors.textMuted,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),

              // Horizontal filter chips
              Row(
                children: [
                  _buildFilterChip('ALL', 'All Items'),
                  const SizedBox(width: 10),
                  _buildFilterChip('ASHANA', 'Ashana Meals 🍱'),
                  const SizedBox(width: 10),
                  _buildFilterChip('CANTEEN', 'Canteen Shop 🛍️'),
                ],
              ),
              const SizedBox(height: 20),

              // Search results list
              Expanded(
                child: results.isNotEmpty
                    ? ListView.builder(
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final item = results[index];
                          final isAshana = item['category'] == 'ASHANA';

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GlassCard(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  // Category mini-avatar
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: isAshana
                                          ? AppColors.electricBlue.withValues(
                                              alpha: 0.1,
                                            )
                                          : Colors.amber.withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isAshana
                                          ? Icons.restaurant_menu_rounded
                                          : Icons.storefront_rounded,
                                      color: isAshana
                                          ? AppColors.electricBlue
                                          : Colors.amber,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 16),

                                  // Details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['title']!,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${item['category']!}  •  ${item['type']!}',
                                          style: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Price
                                  Text(
                                    item['price']!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.search_off_rounded,
                            size: 64,
                            color: AppColors.textMuted,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No items match your criteria',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Try adjusting your search query or filters',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String cat, String label) {
    final isSelected = cat == _selectedCategory;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedCategory = cat),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.electricBlue.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? AppColors.electricBlue
                  : Colors.white.withValues(alpha: 0.08),
              width: 1.2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 10,
              color: isSelected ? Colors.white : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
