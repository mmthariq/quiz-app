import 'dart:convert';

class DeckModel {
  final int id; // Changed from String to int
  final String title; // Changed from name to title
  final String description;

  DeckModel({required this.id, required this.title, required this.description});

  Map<String, dynamic> toMap() {
    // Note: If sending to API, ensure API expects 'title' not 'name' if this toMap is used for POST/PUT
    return {'id': id, 'title': title, 'description': description};
  }

  factory DeckModel.fromMap(Map<String, dynamic> map) {
    // Handle id that could be either int or String from API
    int parsedId;
    if (map['id'] is int) {
      parsedId = map['id'];
    } else if (map['id'] is String) {
      parsedId = int.tryParse(map['id']) ?? 0;
    } else {
      parsedId = 0; // Default value if id is null or other type
    }

    return DeckModel(
      id: parsedId,
      title: map['title'] ?? '', // Changed from 'name' to 'title'
      description: map['description'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory DeckModel.fromJson(String source) =>
      DeckModel.fromMap(json.decode(source));

  DeckModel copyWith({int? id, String? title, String? description}) {
    return DeckModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
    );
  }
}
