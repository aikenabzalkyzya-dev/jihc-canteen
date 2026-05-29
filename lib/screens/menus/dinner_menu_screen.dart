import 'package:flutter/material.dart';

import 'menu_category_screen.dart';

class DinnerMenuScreen extends StatelessWidget {
  const DinnerMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MenuCategoryScreen(category: 'dinner', title: 'Dinner menu');
  }
}
