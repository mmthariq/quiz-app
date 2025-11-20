import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_role.dart';

class AuthService {
  static const String _baseUrl =
      'http://localhost:3000/api/auth'; // Base URL for auth

  UserRole? _currentUserRole;
  String? _currentUserId;
  String? _currentUsername;
  String? _currentUserEmail;

  UserRole? get currentUserRole => _currentUserRole;
  String? get currentUserId => _currentUserId;
  String? get currentUsername => _currentUsername;
  String? get currentUserEmail => _currentUserEmail;

  // In a real app, this might involve saving to shared_preferences
  // or secure storage for session persistence.
  Future<bool> login(String emailOrUsername, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(<String, String>{
          'emailOrUsername': emailOrUsername,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        final userData = responseBody['user'];
        if (userData != null) {
          _currentUserId = userData['id']?.toString();
          _currentUsername = userData['username'];
          _currentUserEmail = userData['email'];
          String roleString = userData['role'] ?? 'student';
          _currentUserRole =
              roleString.toLowerCase() == 'teacher'
                  ? UserRole.teacher
                  : UserRole.student;
          // print('Login successful: User ID: $_currentUserId, Role: $_currentUserRole');
          return true;
        }
        return false;
      } else {
        // print('Login failed: ${response.statusCode} ${response.body}');
        return false;
      }
    } catch (e) {
      // print('Login error: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String role = 'student', // 'student' or 'teacher'
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/register'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(<String, String>{
          'username': username,
          'email': email,
          'password': password,
          'role': role,
        }),
      );

      final responseBody = jsonDecode(response.body);
      if (response.statusCode == 201) {
        // Optionally auto-login or just indicate success
        // For now, just return success and user data
        return {'success': true, 'data': responseBody};
      } else {
        return {
          'success': false,
          'message': responseBody['message'] ?? 'Registration failed',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Registration error: $e'};
    }
  }

  Future<void> logout() async {
    _currentUserRole = null;
    _currentUserId = null;
    _currentUsername = null;
    _currentUserEmail = null;
    // In a real app, also clear any stored session data (e.g., from shared_preferences)
    // print('User logged out');
  }

  String? getAuthHeaderValue() {
    // This header is not used by the current backend, but kept for compatibility
    // if other parts of the Flutter app rely on it.
    if (_currentUserRole != null) {
      return _currentUserRole == UserRole.teacher
          ? 'Guru'
          : 'Murid'; // Or 'teacher'/'student' if preferred
    }
    return null;
  }
}
