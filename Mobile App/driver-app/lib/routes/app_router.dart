import 'package:flutter/material.dart';
import '../models/parking_history_model.dart';
import '../models/parking_lot_model.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/history/parking_history_details_screen.dart';
import '../screens/history/parking_history_screen.dart';
import '../screens/main/main_navigation_screen.dart';
import '../screens/parking/parking_lot_details_screen.dart';
import '../screens/parking/parking_lots_screen.dart';
import '../screens/payment/payment_preview_screen.dart';
import '../screens/payment/payment_success_screen.dart';
import '../screens/profile/about_screen.dart';
import '../screens/session/active_session_screen.dart';
import '../screens/splash/splash_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String parkingLots = '/parking-lots';
  static const String parkingLotDetails = '/parking-lots/details';
  static const String activeSession = '/session/active';
  static const String paymentPreview = '/payment/preview';
  static const String paymentSuccess = '/payment/success';
  static const String parkingHistory = '/history';
  static const String parkingHistoryDetails = '/history/details';
  static const String about = '/profile/about';
}

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _buildRoute(const SplashScreen(), settings);
      case AppRoutes.login:
        return _buildRoute(const LoginScreen(), settings);
      case AppRoutes.register:
        return _buildRoute(const RegisterScreen(), settings);
      case AppRoutes.home:
        return _buildRoute(const MainNavigationScreen(), settings);
      case AppRoutes.parkingLots:
        return _buildRoute(const ParkingLotsScreen(), settings);
      case AppRoutes.parkingLotDetails:
        final lot = settings.arguments as ParkingLot;
        return _buildRoute(ParkingLotDetailsScreen(lot: lot), settings);
      case AppRoutes.activeSession:
        return _buildRoute(const ActiveSessionScreen(), settings);
      case AppRoutes.paymentPreview:
        return _buildRoute(const PaymentPreviewScreen(), settings);
      case AppRoutes.paymentSuccess:
        return _buildRoute(const PaymentSuccessScreen(), settings);
      case AppRoutes.parkingHistory:
        return _buildRoute(const ParkingHistoryScreen(), settings);
      case AppRoutes.parkingHistoryDetails:
        final entry = settings.arguments as ParkingHistory;
        return _buildRoute(ParkingHistoryDetailsScreen(entry: entry), settings);
      case AppRoutes.about:
        return _buildRoute(const AboutScreen(), settings);
      default:
        return _buildRoute(
          Scaffold(
            body: Center(child: Text('Route "${settings.name}" not found')),
          ),
          settings,
        );
    }
  }

  static PageRoute _buildRoute(Widget screen, RouteSettings settings) {
    return MaterialPageRoute(builder: (_) => screen, settings: settings);
  }
}
