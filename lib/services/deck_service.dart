import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/deck_model.dart';
import 'auth_service.dart'; // To get user role for headers

class DeckService {
  final String _baseUrl =
      'http://localhost:3000/api'; // Updated API URL for local backend
  final AuthService _authService;

  DeckService(this._authService);

  Future<Map<String, String>> _getHeaders() async {
    final role = _authService.getAuthHeaderValue();
    final headers = {'Content-Type': 'application/json; charset=UTF-8'};
    if (role != null) {
      headers['X-User-Role'] = role;
    }
    return headers;
  }

  Future<List<DeckModel>> getDecks() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/decks'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        List<DeckModel> decks =
            body.map((dynamic item) => DeckModel.fromMap(item)).toList();
        return decks;
      } else {
        // Consider more specific error handling based on status codes
        throw Exception(
          'Failed to load decks: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      // Handle network errors or other exceptions
      throw Exception('Failed to load decks: $e');
    }
  }

  Future<DeckModel> createDeck(String title, String description) async {
    final userId = _authService.currentUserId;
    if (userId == null) {
      throw Exception("User not logged in. Cannot create deck.");
    }

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/decks'),
        headers: await _getHeaders(),
        body: jsonEncode(<String, String>{
          'title': title, // Changed from 'name' to 'title'
          'description': description,
          'user_id': userId, // Added user_id
        }),
      );

      if (response.statusCode == 201) {
        // 201 Created
        return DeckModel.fromJson(response.body);
      } else {
        throw Exception(
          'Failed to create deck: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Failed to create deck: $e');
    }
  }

  Future<DeckModel> updateDeck(
    int id, // Changed from String to int
    String title, // Changed from name to title
    String description,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/decks/$id'), // No need for toString() conversion
        headers: await _getHeaders(),
        body: jsonEncode(<String, dynamic>{
          'id': id, // Include ID in the request body
          'title': title, // Changed from 'name' to 'title'
          'description': description,
        }),
      );

      if (response.statusCode == 200) {
        return DeckModel.fromJson(response.body);
      } else {
        throw Exception(
          'Failed to update deck: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Failed to update deck: $e');
    }
  }

  Future<void> deleteDeck(int id) async {
    // Changed from String to int
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/decks/$id'), // No need for toString() conversion
        headers: await _getHeaders(),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        // 204 No Content is also a success
        throw Exception(
          'Failed to delete deck: ${response.statusCode} ${response.body}',
        );
      }
      // No return value needed for delete if successful
    } catch (e) {
      throw Exception('Failed to delete deck: $e');
    }
  }
}
