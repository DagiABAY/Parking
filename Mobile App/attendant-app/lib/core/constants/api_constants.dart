

class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://localhost:8080';

  static const String login = '/api/auth/login';
  static const String dashboard = '/api/attendant/dashboard';
  static const String pendingSessions = '/api/attendant/sessions/pending';
  static const String allSessions = '/api/attendant/sessions';
  static const String paidPayments = '/api/attendant/payments/paid';

  static String confirmExit(String paymentId) =>
      '/api/attendant/payments/$paymentId/confirm-exit';

  static String approveSession(String sessionId) =>
      '/api/attendant/sessions/$sessionId/approve';

  static String rejectSession(String sessionId) =>
      '/api/attendant/sessions/$sessionId/reject';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}