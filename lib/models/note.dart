import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum NoteCategory { journal, idea, reflection, learning, plan }
enum NoteColor { parchment, gold, red, green, blue, purple }

extension NoteColorExt on NoteColor {
  Color get color {
    switch (this) {
      case NoteColor.parchment: return const Color(0xFFF5E6C8);
      case NoteColor.gold: return const Color(0xFFD4A017);
      case NoteColor.red: return const Color(0xFF8B1A1A);
      case NoteColor.green: return const Color(0xFF4CAF50);
      case NoteColor.blue: return const Color(0xFF5B9BD5);
      case NoteColor.purple: return const Color(0xFF8E44AD);
    }
  }
}

extension NoteCategoryExt on NoteCategory {
  String get displayName {
    switch (this) {
      case NoteCategory.journal: return 'Journal';
      case NoteCategory.idea: return 'Idea';
      case NoteCategory.reflection: return 'Reflection';
      case NoteCategory.learning: return 'Learning';
      case NoteCategory.plan: return 'Plan';
    }
  }

  String get icon {
    switch (this) {
      case NoteCategory.journal: return '📖';
      case NoteCategory.idea: return '💡';
      case NoteCategory.reflection: return '🔮';
      case NoteCategory.learning: return '📚';
      case NoteCategory.plan: return '🗺️';
    }
  }
}

class Note {
  final String id;
  String title;
  String content;
  NoteCategory category;
  List<String> tags;
  DateTime createdAt;
  DateTime updatedAt;
  bool isPinned;
  NoteColor color;
  List<String> linkedQuestIds;
  int? moodScore;

  Note({
    String? id,
    required this.title,
    required this.content,
    this.category = NoteCategory.journal,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isPinned = false,
    this.color = NoteColor.parchment,
    List<String>? linkedQuestIds,
    this.moodScore,
  })  : id = id ?? const Uuid().v4(),
        tags = tags ?? [],
        linkedQuestIds = linkedQuestIds ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Note copyWith({
    String? title,
    String? content,
    NoteCategory? category,
    List<String>? tags,
    bool? isPinned,
    NoteColor? color,
    int? moodScore,
    DateTime? updatedAt,
  }) {
    return Note(
      id: this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      tags: tags ?? List.from(this.tags),
      isPinned: isPinned ?? this.isPinned,
      color: color ?? this.color,
      moodScore: moodScore ?? this.moodScore,
      createdAt: this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      linkedQuestIds: List.from(this.linkedQuestIds),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'category': category.index,
    'tags': tags,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'isPinned': isPinned,
    'color': color.index,
    'linkedQuestIds': linkedQuestIds,
    'moodScore': moodScore,
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'],
    title: json['title'],
    content: json['content'],
    category: json['category'] != null ? NoteCategory.values[json['category']] : NoteCategory.journal,
    tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
    createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
    isPinned: json['isPinned'] ?? false,
    color: json['color'] != null ? NoteColor.values[json['color']] : NoteColor.parchment,
    linkedQuestIds: json['linkedQuestIds'] != null ? List<String>.from(json['linkedQuestIds']) : [],
    moodScore: json['moodScore'],
  );

  String toJsonString() => jsonEncode(toJson());
  factory Note.fromJsonString(String s) => Note.fromJson(jsonDecode(s));
}
