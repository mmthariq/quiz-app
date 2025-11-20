import 'dart:convert';

class CardModel {
  final String id;
  final int deckId;
  final String question;
  final String answer;

  CardModel({
    required this.id,
    required this.deckId,
    required this.question,
    required this.answer,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'deckId': deckId, 'question': question, 'answer': answer};
  }

  factory CardModel.fromMap(Map<String, dynamic> map) {
    // Debug log
    print('CardModel.fromMap received: $map');

    // Handle deckId that could be either int or String from API
    // Also handle different field names (deck_id vs deckId)
    int parsedDeckId;
    if (map['deckId'] != null) {
      if (map['deckId'] is int) {
        parsedDeckId = map['deckId'];
      } else if (map['deckId'] is String) {
        parsedDeckId = int.tryParse(map['deckId']) ?? 0;
      } else {
        parsedDeckId = 0;
      }
    } else if (map['deck_id'] != null) {
      if (map['deck_id'] is int) {
        parsedDeckId = map['deck_id'];
      } else if (map['deck_id'] is String) {
        parsedDeckId = int.tryParse(map['deck_id']) ?? 0;
      } else {
        parsedDeckId = 0;
      }
    } else {
      parsedDeckId = 0;
    }

    return CardModel(
      id: map['id'] ?? '',
      deckId: parsedDeckId,
      question: map['question'] ?? '',
      answer: map['answer'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory CardModel.fromJson(String source) =>
      CardModel.fromMap(json.decode(source));

  CardModel copyWith({
    String? id,
    int? deckId,
    String? question,
    String? answer,
  }) {
    return CardModel(
      id: id ?? this.id,
      deckId: deckId ?? this.deckId,
      question: question ?? this.question,
      answer: answer ?? this.answer,
    );
  }
}
