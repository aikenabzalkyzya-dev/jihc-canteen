import 'package:flutter/material.dart';

import '../../widgets/glass_card.dart';
import '../../widgets/orbit_logo.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            OrbitLogo(size: 30, showGlow: false),
            SizedBox(width: 10),
            Text('Help Center'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: const [
          GlassCard(
            child: Text(
              'FAQ\n\n'
              '1) Why can’t I see menus?\n'
              '- The admin needs to add items into Firestore `menus` collection.\n\n'
              '2) I can’t login with Google\n'
              '- Ensure Google Sign-In is enabled in Firebase Auth and SHA-1 is added (Android).\n\n'
              '3) Profile photo upload fails\n'
              '- Check Firebase Storage rules + permissions.\n',
              style: TextStyle(height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
