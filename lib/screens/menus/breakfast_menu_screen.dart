import 'package:flutter/material.dart';

import 'menu_category_screen.dart';

class BreakfastMenuScreen extends StatelessWidget {
  const BreakfastMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MenuCategoryScreen(
      category: 'breakfast',
      title: 'Breakfast menu',
    );
  }
}
