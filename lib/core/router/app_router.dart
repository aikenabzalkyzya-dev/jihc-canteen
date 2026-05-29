import 'package:flutter/material.dart';

import '../../screens/about/about_screen.dart';
import '../../screens/admin/admin_dashboard_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/onboarding/onboarding_1_screen.dart';
import '../../screens/onboarding/onboarding_2_screen.dart';
import '../../screens/onboarding/onboarding_3_screen.dart';
import '../../screens/payment/payment_calculator_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/profile/upload_image_screen.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/splash/splash_screen.dart';
import '../../utils/app_colors.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding1 = '/onboarding-1';
  static const String onboarding2 = '/onboarding-2';
  static const String onboarding3 = '/onboarding-3';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String uploadImage = '/upload-image';
  static const String paymentCalculator = '/payment-calculator';
  static const String adminDashboard = '/admin-dashboard';
  static const String search = '/search';
  static const String settings = '/settings';
  static const String about = '/about';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _material(const SplashScreen(), settings);
      case AppRoutes.onboarding1:
        return _material(const Onboarding1Screen(), settings);
      case AppRoutes.onboarding2:
        return _material(const Onboarding2Screen(), settings);
      case AppRoutes.onboarding3:
        return _material(const Onboarding3Screen(), settings);
      case AppRoutes.login:
        return _material(const LoginScreen(), settings);
      case AppRoutes.register:
        return _material(const RegisterScreen(), settings);
      case AppRoutes.forgotPassword:
        return _material(const ForgotPasswordScreen(), settings);
      case AppRoutes.home:
        return _material(const HomeScreen(), settings);
      case AppRoutes.profile:
        return _material(const ProfileScreen(), settings);
      case AppRoutes.uploadImage:
        return _material(const UploadImageScreen(), settings);
      case AppRoutes.paymentCalculator:
        return _material(const PaymentCalculatorScreen(), settings);
      case AppRoutes.adminDashboard:
        return _material(const AdminDashboardScreen(), settings);
      case AppRoutes.search:
        return _material(const SearchScreen(), settings);
      case AppRoutes.settings:
        return _material(const SettingsScreen(), settings);
      case AppRoutes.about:
        return _material(const AboutScreen(), settings);
      default:
        return _material(const _NotFoundScreen(), settings);
    }
  }

  static PageRouteBuilder<dynamic> _material(
    Widget child,
    RouteSettings settings,
  ) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, page) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.02, 0.02),
              end: Offset.zero,
            ).animate(curved),
            child: page,
          ),
        );
      },
    );
  }
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Route not found')),
      body: const Center(
        child: Text(
          'The requested page does not exist.',
          style: TextStyle(color: AppColors.textMuted),
        ),
      ),
    );
  }
}
