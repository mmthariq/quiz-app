import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/card_model.dart';
import 'auth_service.dart'; // To get user role for headers

class CardService {
  final String _baseUrl =
      'http://localhost:3000/api'; // Updated API URL for local backend
  final AuthService _authService;

  CardService(this._authService);

  Future<Map<String, String>> _getHeaders() async {
    final role = _authService.getAuthHeaderValue();
    final headers = {'Content-Type': 'application/json; charset=UTF-8'};
    if (role != null) {
      headers['X-User-Role'] = role;
    }
    return headers;
  }

  Future<List<CardModel>> getCards(int deckId) async {
    try {
      print('Getting cards for deckId: $deckId'); // Debug log

      final response = await http.get(
        Uri.parse('$_baseUrl/cards/deck/$deckId'),
        headers: await _getHeaders(),
      );

      print('GetCards response status: ${response.statusCode}'); // Debug log

      if (response.statusCode == 200) {
        try {
          final responseBody = response.body;
          print('GetCards raw response body: $responseBody'); // Debug log

          if (responseBody.isEmpty) {
            print('Empty response body, returning empty list');
            return [];
          }

          List<dynamic> body = jsonDecode(responseBody);
          print('Decoded JSON body: $body'); // Debug log

          if (body == null) {
            print('Null body after decode, returning empty list');
            return [];
          }

          List<CardModel> cards = [];
          for (var item in body) {
            try {
              print('Processing card item: $item'); // Debug log

              // Handle null or missing id
              String id = '';
              if (item['id'] != null) {
                id = item['id'].toString();
              }

              // Handle deckId that could be either int or String from API
              int parsedDeckId = deckId; // Default to the deckId we requested
              if (item['deckId'] != null) {
                if (item['deckId'] is int) {
                  parsedDeckId = item['deckId'];
                } else if (item['deckId'] is String) {
                  parsedDeckId = int.tryParse(item['deckId']) ?? deckId;
                }
              } else if (item['deck_id'] != null) {
                if (item['deck_id'] is int) {
                  parsedDeckId = item['deck_id'];
                } else if (item['deck_id'] is String) {
                  parsedDeckId = int.tryParse(item['deck_id']) ?? deckId;
                }
              }

              // Get question and answer, with fallbacks
              String question = item['question'] ?? '';
              String answer = item['answer'] ?? '';

              CardModel card = CardModel(
                id: id,
                deckId: parsedDeckId,
                question: question,
                answer: answer,
              );

              print(
                'Created card: id=$id, deckId=$parsedDeckId, question=$question',
              ); // Debug log
              cards.add(card);
            } catch (e) {
              print(
                'Error processing card item: $e for item: $item',
              ); // Debug log
              // Continue to next item instead of failing the whole request
            }
          }

          print('Successfully processed ${cards.length} cards'); // Debug log
          return cards;
        } catch (parseError) {
          print('Error parsing cards response: $parseError'); // Debug log
          throw Exception('Failed to parse cards data: $parseError');
        }
      } else if (response.statusCode == 404) {
        // If the deck exists but has no cards, API might return 404
        print('404 response, returning empty list');
        return [];
      } else {
        print('Error response: ${response.statusCode} ${response.body}');
        throw Exception(
          'Failed to load cards for deck $deckId: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      print('Exception in getCards: $e'); // Debug log
      throw Exception('Failed to load cards for deck $deckId: $e');
    }
  }

  Future<CardModel> createCard(
    int deckId,
    String question,
    String answer,
  ) async {
    try {
      final requestBody = jsonEncode(<String, dynamic>{
        'deck_id': deckId,
        'question': question,
        'answer': answer,
      });

      print('Request body: $requestBody'); // Debug log

      final response = await http.post(
        Uri.parse('$_baseUrl/cards'),
        headers: await _getHeaders(),
        body: requestBody,
      );

      print('Response status: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode == 201) {
        try {
          // Manually create the CardModel to ensure correct field mapping
          final Map<String, dynamic> responseData = jsonDecode(response.body);
          return CardModel(
            id: responseData['id'] ?? '',
            deckId: deckId, // Use the deckId we already know
            question: question, // Use the question we already know
            answer: answer, // Use the answer we already know
          );
        } catch (parseError) {
          print('Error parsing response: $parseError'); // Debug log
          throw Exception('Failed to parse card data: $parseError');
        }
      } else {
        throw Exception(
          'Failed to create card for deck $deckId: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      print('Exception in createCard: $e'); // Debug log
      throw Exception('Failed to create card for deck $deckId: $e');
    }
  }

  Future<CardModel> updateCard(
    int deckId,
    String cardId,
    String question,
    String answer,
  ) async {
    try {
      final requestBody = jsonEncode(<String, dynamic>{
        'deck_id': deckId,
        'question': question,
        'answer': answer,
      });

      print('Update request body: $requestBody'); // Debug log

      final response = await http.put(
        Uri.parse('$_baseUrl/cards/$cardId'),
        headers: await _getHeaders(),
        body: requestBody,
      );

      print('Update response status: ${response.statusCode}'); // Debug log
      print('Update response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        try {
          // Manually create the CardModel to ensure correct field mapping
          final Map<String, dynamic> responseData = jsonDecode(response.body);
          return CardModel(
            id: cardId, // Use the cardId we already know
            deckId: deckId, // Use the deckId we already know
            question: question, // Use the question we already know
            answer: answer, // Use the answer we already know
          );
        } catch (parseError) {
          print('Error parsing update response: $parseError'); // Debug log
          throw Exception('Failed to parse updated card data: $parseError');
        }
      } else {
        throw Exception(
          'Failed to update card $cardId for deck $deckId: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      print('Exception in updateCard: $e'); // Debug log
      throw Exception('Failed to update card $cardId for deck $deckId: $e');
    }
  }

  Future<void> deleteCard(int deckId, String cardId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/cards/$cardId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception(
          'Failed to delete card $cardId for deck $deckId: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Failed to delete card $cardId for deck $deckId: $e');
    }
  }
}
