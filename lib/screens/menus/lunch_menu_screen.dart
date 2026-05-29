import 'package:flutter/material.dart';

import 'menu_category_screen.dart';

class LunchMenuScreen extends StatelessWidget {
  const LunchMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MenuCategoryScreen(category: 'lunch', title: 'Lunch menu');
  }
}
