import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_boot_provider.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import '../widgets/orbit_logo.dart';

class FirebaseSetupErrorScreen extends StatelessWidget {
  const FirebaseSetupErrorScreen({super.key, this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const OrbitLogo(size: 96),
              const SizedBox(height: 18),
              Text(
                'JIHC SMART CANTEEN',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Firebase isn’t configured yet.\nAdd your Firebase config files and rerun.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                ),
                child: Text(
                  (error ?? 'No Firebase Options configured yet').toString(),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  // Enable Demo / Mock Mode
                  AuthService.useMock = true;
                  context.read<AppBootProvider>().bypassToDemoMode();
                },
                icon: const Icon(Icons.bolt_rounded, color: Colors.white),
                label: const Text(
                  'Continue in Demo Mode',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.electricBlue,
                  shadowColor: AppColors.electricBlue.withValues(alpha: 0.8),
                  elevation: 12,
                  minimumSize: const Size(double.infinity, 54),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Runs the application completely in-memory with real-time simulations!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
