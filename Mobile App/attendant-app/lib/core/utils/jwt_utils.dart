import 'dart:convert';

/// Minimal JWT payload decoder. No signature verification is performed -
/// this is only used client-side to read display claims (e.g. name),
/// never to authorize requests.
class JwtUtils {
  JwtUtils._();

  static Map<String, dynamic> decodePayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return {};

      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(decoded);

      return map is Map<String, dynamic> ? map : {};
    } catch (_) {
      return {};
    }
  }

  static String? extractName(String token) {
    final payload = decodePayload(token);
    final name = payload['name'] ?? payload['fullName'] ?? payload['username'];
    return name is String && name.isNotEmpty ? name : null;
  }
}
