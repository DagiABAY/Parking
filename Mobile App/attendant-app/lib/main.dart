import 'package:flutter/material.dart';
import 'package:parking_attendant_app/providers/confirm_exit_provider.dart';
import 'package:parking_attendant_app/services/payment_service.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/pending_requests_provider.dart';
import 'providers/sessions_provider.dart';
import 'routes/app_router.dart';
import 'routes/app_routes.dart';
import 'services/api_client.dart';
import 'services/attendant_session_service.dart';
import 'services/auth_service.dart';
import 'services/dashboard_service.dart';
import 'services/storage_service.dart';

void main() {
  runApp(const ParkingAttendantApp());
}

class ParkingAttendantApp extends StatelessWidget {
  const ParkingAttendantApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storageService = StorageService();
    final apiClient = ApiClient(storageService);
    final authService = AuthService(apiClient);
    final dashboardService = DashboardService(apiClient);
    final attendantSessionService = AttendantSessionService(apiClient);
    final confirmExitService = PaymentService(apiClient);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authService: authService,
            storageService: storageService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => DashboardProvider(dashboardService),
        ),
        ChangeNotifierProvider(
          create: (_) => PendingRequestsProvider(attendantSessionService),
        ),
        ChangeNotifierProvider(
          create: (_) => SessionsProvider(attendantSessionService),
        ),
        ChangeNotifierProvider(
          create: (_) => ConfirmExitProvider(confirmExitService),
        ),
      ],
      child: MaterialApp(
        title: 'Parking Attendant',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.lightTheme,
        themeMode: ThemeMode.light,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}
