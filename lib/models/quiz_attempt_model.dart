import 'dart:convert';

class QuizAttemptModel {
  final String id;
  final int deckId; // Changed from String to int
  final DateTime date;
  final int score;
  final int correctAnswers;
  final int incorrectAnswers;

  QuizAttemptModel({
    required this.id,
    required this.deckId, // Changed from String to int
    required this.date,
    required this.score,
    required this.correctAnswers,
    required this.incorrectAnswers,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'deckId': deckId,
      'date': date.toIso8601String(),
      'score': score,
      'correctAnswers': correctAnswers,
      'incorrectAnswers': incorrectAnswers,
    };
  }

  factory QuizAttemptModel.fromMap(Map<String, dynamic> map) {
    return QuizAttemptModel(
      id: map['id'] ?? '',
      deckId:
          map['deckId'] is String
              ? int.tryParse(map['deckId']) ?? 0
              : map['deckId']?.toInt() ?? 0, // Handle String or int from map
      date: DateTime.parse(map['date']),
      score: map['score']?.toInt() ?? 0,
      correctAnswers: map['correctAnswers']?.toInt() ?? 0,
      incorrectAnswers: map['incorrectAnswers']?.toInt() ?? 0,
    );
  }

  String toJson() => json.encode(toMap());

  factory QuizAttemptModel.fromJson(String source) =>
      QuizAttemptModel.fromMap(json.decode(source));

  QuizAttemptModel copyWith({
    String? id,
    int? deckId, // Changed from String to int
    DateTime? date,
    int? score,
    int? correctAnswers,
    int? incorrectAnswers,
  }) {
    return QuizAttemptModel(
      id: id ?? this.id,
      deckId: deckId ?? this.deckId,
      date: date ?? this.date,
      score: score ?? this.score,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      incorrectAnswers: incorrectAnswers ?? this.incorrectAnswers,
    );
  }
}
