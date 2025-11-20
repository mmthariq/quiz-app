import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quiz_attempt_model.dart';
import 'auth_service.dart';

class StatisticsService {
  final String _baseUrl =
      'http://localhost:3000/api'; // Updated API URL for local backend
  final AuthService _authService;

  StatisticsService(this._authService);

  Future<Map<String, String>> _getHeaders() async {
    final role = _authService.getAuthHeaderValue();
    final headers = {'Content-Type': 'application/json; charset=UTF-8'};
    if (role != null) {
      headers['X-User-Role'] = role;
    }
    return headers;
  }

  Future<QuizAttemptModel> saveAttempt(QuizAttemptModel attempt) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/attempts'), // Updated endpoint
        headers: await _getHeaders(),
        body:
            attempt
                .toJson(), // Assuming QuizAttemptModel has toJson() which includes user_id and deck_id
      );

      if (response.statusCode == 201) {
        return QuizAttemptModel.fromJson(response.body);
      } else {
        throw Exception(
          'Failed to save quiz attempt: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Failed to save quiz attempt: $e');
    }
  }

  // Renamed to reflect backend capability, or we need a new backend endpoint
  Future<List<QuizAttemptModel>> getAttemptsForUser(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/attempts/user/$userId'), // Updated endpoint
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        List<QuizAttemptModel> attempts =
            body.map((dynamic item) => QuizAttemptModel.fromMap(item)).toList();
        return attempts;
      } else {
        throw Exception(
          'Failed to load attempts for user $userId: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Failed to load attempts for user $userId: $e');
    }
  }

  // You could add more methods here, e.g., get overall statistics, etc.
}
