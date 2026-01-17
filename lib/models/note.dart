import 'dart:convert';

class Note {
  String id;
  String title;
  String content;
  DateTime date;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
  });

  // Convert Note to Map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date': date.toIso8601String(),
    };
  }

  // Create Note from Map
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      date: DateTime.parse(map['date']),
    );
  }

  // Convert Note to JSON string
  String toJson() {
    return '{"id":"$id","title":"$title","content":"$content","date":"${date.toIso8601String()}"}';
  }

  // Create Note from JSON string
  factory Note.fromJson(String json) {
    final map = jsonDecode(json);
    return Note.fromMap(map);
  }
}