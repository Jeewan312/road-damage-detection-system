import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = 'http://10.0.2.2:5098';

  Future<({bool ok, String message})> signUp({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fullName': fullName,
          'email': email,
          'phoneNumber': phoneNumber,
          'password': password,
        }),
      );

      if (res.statusCode == 200) {
        return (ok: true, message: 'Account created successfully');
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (ok: false, message: (data['message'] ?? 'Signup failed').toString());
    } catch (_) {
      return (ok: false, message: 'Cannot connect to server. Is RoadFix.Api running?');
    }
  }

  Future<({bool ok, String message, Map<String, dynamic>? user})> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        return (
          ok: true,
          message: (data['message'] ?? 'Login successful').toString(),
          user: data,
        );
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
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
}