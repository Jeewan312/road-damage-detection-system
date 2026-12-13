import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Check backend/RoadFix.Api/Properties/launchSettings.json for your exact HTTP port (e.g. 5000 or 5098)
  static const String baseUrl = 'http://10.0.2.2:5098';

  static Future<({bool ok, String message})> register({
    required String email,
    required String password,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      );

      final data = _decodeBody(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return (
          ok: true,
          message: (data['message'] ?? 'Account created successfully').toString(),
        );
      }

      return (
        ok: false,
        message: (data['message'] ?? 'Signup failed').toString(),
      );
    } catch (_) {
      return (
        ok: false,
        message: 'Cannot connect to server. Is RoadFix.Api running?',
      );
    }
  }

  static Future<({bool ok, String message, Map<String, dynamic>? user})> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      );

      final data = _decodeBody(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userId', (data['userId'] ?? '').toString());
        await prefs.setString('userEmail', (data['email'] ?? email.trim()).toString());

        return (
          ok: true,
          message: (data['message'] ?? 'Login successful').toString(),
          user: data,
        );
      }

      return (
        ok: false,
        message: (data['message'] ?? 'Invalid email or password').toString(),
        user: null,
      );
    } catch (_) {
      return (
        ok: false,
        message: 'Cannot connect to server. Is RoadFix.Api running?',
        user: null,
      );
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    await prefs.remove('userEmail');
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userId');
  }

  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userEmail');
  }

  static Map<String, dynamic> _decodeBody(String body) {
    if (body.isEmpty) return {};
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }
}