import 'dart:convert';
import 'package:uuid/uuid.dart';

class MoodEntry {
  final String id;
  DateTime timestamp;
  int score; // 1-5  (1=Darkest Hour, 5=Triumphant Soul)
  List<String> emotions;
  String? note;
  String? triggeredBy;

  String get emoji {
    switch (score) {
      case 1: return '🌑';
      case 2: return '🌙';
      case 3: return '🌓';
      case 4: return '🌔';
      case 5: return '🌕';
      default: return '🌑';
    }
  }

  MoodEntry({
    String? id,
    DateTime? timestamp,
    required this.score,
    List<String>? emotions,
    this.note,
    this.triggeredBy,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now(),
        emotions = emotions ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'score': score,
    'emotions': emotions,
    'note': note,
    'triggeredBy': triggeredBy,
  };

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
    id: json['id'],
    timestamp: DateTime.parse(json['timestamp']),
    score: json['score'] ?? 3,
    emotions: json['emotions'] != null ? List<String>.from(json['emotions']) : [],
    note: json['note'],
    triggeredBy: json['triggeredBy'],
  );

  String toJsonString() => jsonEncode(toJson());
  factory MoodEntry.fromJsonString(String s) => MoodEntry.fromJson(jsonDecode(s));
}
