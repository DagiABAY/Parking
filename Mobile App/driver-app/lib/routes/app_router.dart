import 'package:flutter/material.dart';
import '../models/parking_lot_model.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/parking/parking_lot_details_screen.dart';
import '../screens/parking/parking_lots_screen.dart';
import '../screens/splash/splash_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String parkingLots = '/parking-lots';
  static const String parkingLotDetails = '/parking-lots/details';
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
        return _buildRoute(const HomeScreen(), settings);
      case AppRoutes.parkingLots:
        return _buildRoute(const ParkingLotsScreen(), settings);
      case AppRoutes.parkingLotDetails:
        final lot = settings.arguments as ParkingLot;
        return _buildRoute(ParkingLotDetailsScreen(lot: lot), settings);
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
