import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../providers/app_boot_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/orbit_logo.dart';
import '../firebase_setup_error_screen.dart';
import '../onboarding/onboarding_1_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final boot = context.watch<AppBootProvider>();
    if (_navigated) return;

    if (boot.state == AppBootState.firebaseReady) {
      _navigated = true;
      Future<void>.delayed(const Duration(milliseconds: 1050), () {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const Onboarding1Screen()),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final boot = context.watch<AppBootProvider>();
    if (boot.state == AppBootState.firebaseError) {
      return FirebaseSetupErrorScreen(error: boot.firebaseError);
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.25),
            radius: 1.2,
            colors: [Color(0xFF08101D), AppColors.bg],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const OrbitLogo(
                  size: 108,
                ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                const SizedBox(height: 18),
                Text(
                      'JIHC SMART CANTEEN',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                    )
                    .animate()
                    .fadeIn(duration: 450.ms)
                    .slideY(begin: 0.25, end: 0, curve: Curves.easeOut),
                const SizedBox(height: 10),
                Text(
                      'Order smarter. Skip the queue.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 450.ms, delay: 120.ms)
                    .slideY(begin: 0.25, end: 0, curve: Curves.easeOut),
                const SizedBox(height: 30),
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: AppColors.electricBlue,
                  ),
                ).animate().fadeIn(duration: 300.ms, delay: 250.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
