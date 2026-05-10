import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum QuestDifficulty { trivial, easy, medium, hard, epic }
enum QuestCategory { physical, mental, social, creative, financial, spiritual }
enum QuestStatus { active, completed, failed, archived }
enum QuestPriority { low, normal, high, urgent }

extension QuestPriorityExt on QuestPriority {
  String get displayName {
    switch (this) {
      case QuestPriority.low: return 'Low';
      case QuestPriority.normal: return 'Normal';
      case QuestPriority.high: return 'High';
      case QuestPriority.urgent: return 'Urgent';
    }
  }

  double get xpMultiplier {
    switch (this) {
      case QuestPriority.low: return 0.8;
      case QuestPriority.normal: return 1.0;
      case QuestPriority.high: return 1.3;
      case QuestPriority.urgent: return 1.6;
    }
  }

  Color get color {
    switch (this) {
      case QuestPriority.low: return const Color(0xFF9A8460); // parchmentDim
      case QuestPriority.normal: return const Color(0xFF5B9BD5); // blueBright
      case QuestPriority.high: return const Color(0xFFFF9B00); // orange
      case QuestPriority.urgent: return const Color(0xFFCC3333); // red
    }
  }
}

extension QuestDifficultyExt on QuestDifficulty {
  String get displayName {
    switch (this) {
      case QuestDifficulty.trivial: return 'Trivial';
      case QuestDifficulty.easy:   return 'Easy';
      case QuestDifficulty.medium: return 'Medium';
      case QuestDifficulty.hard:   return 'Hard';
      case QuestDifficulty.epic:   return 'Epic';
    }
  }

  int get xpReward {
    switch (this) {
      case QuestDifficulty.trivial: return 5;
      case QuestDifficulty.easy:   return 15;
      case QuestDifficulty.medium: return 35;
      case QuestDifficulty.hard:   return 75;
      case QuestDifficulty.epic:   return 150;
    }
  }

  String get colorHex {
    switch (this) {
      case QuestDifficulty.trivial: return '#9A8460';
      case QuestDifficulty.easy:   return '#4CAF50';
      case QuestDifficulty.medium: return '#5B9BD5';
      case QuestDifficulty.hard:   return '#CC3333';
      case QuestDifficulty.epic:   return '#9B59B6';
    }
  }
}

extension QuestCategoryExt on QuestCategory {
  String get displayName {
    switch (this) {
      case QuestCategory.physical:  return 'Physical';
      case QuestCategory.mental:    return 'Mental';
      case QuestCategory.social:    return 'Social';
      case QuestCategory.creative:  return 'Creative';
      case QuestCategory.financial: return 'Financial';
      case QuestCategory.spiritual: return 'Spiritual';
    }
  }

  String get icon {
    switch (this) {
      case QuestCategory.physical:  return '⚔️';
      case QuestCategory.mental:    return '📚';
      case QuestCategory.social:    return '🤝';
      case QuestCategory.creative:  return '🎨';
      case QuestCategory.financial: return '💰';
      case QuestCategory.spiritual: return '✨';
    }
  }

  String get colorHex {
    switch (this) {
      case QuestCategory.physical:  return '#CC3333';
      case QuestCategory.mental:    return '#5B9BD5';
      case QuestCategory.social:    return '#4CAF50';
      case QuestCategory.creative:  return '#9B59B6';
      case QuestCategory.financial: return '#D4A017';
      case QuestCategory.spiritual: return '#E8D5A3';
    }
  }
}

extension QuestCategoryColorExt on QuestCategory {
  Color get color {
    final hexCode = colorHex.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }
}

class Subtask {
  final String id;
  String title;
  bool isCompleted;

  Subtask({
    String? id,
    required this.title,
    this.isCompleted = false,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'isCompleted': isCompleted,
  };

  factory Subtask.fromJson(Map<String, dynamic> json) => Subtask(
    id: json['id'],
    title: json['title'],
    isCompleted: json['isCompleted'] ?? false,
  );
}

class Quest {
  final String id;
  String title;
  String? description;
  String? notes;
  QuestDifficulty difficulty;
  QuestCategory category;
  QuestStatus status;
  QuestPriority priority;
  DateTime createdAt;
  DateTime? completedAt;
  
  DateTime? dueDate;
  DateTime? reminderTime;
  
  List<Subtask> subtasks;
  List<String> tags;
  String? attachedHabitId;
  
  int? estimatedMinutes;
  int? actualMinutes;

  bool isRecurring;
  String? recurringPattern; // 'daily', 'weekly', etc.
  List<int>? recurringDays; // 0=Mon..6=Sun for weekly recurrence

  Quest({
    String? id,
    required this.title,
    this.description,
    this.notes,
    this.difficulty = QuestDifficulty.easy,
    this.category = QuestCategory.mental,
    this.status = QuestStatus.active,
    this.priority = QuestPriority.normal,
    DateTime? createdAt,
    this.completedAt,
    this.dueDate,
    this.reminderTime,
    List<Subtask>? subtasks,
    List<String>? tags,
    this.attachedHabitId,
    this.estimatedMinutes,
    this.actualMinutes,
    this.isRecurring = false,
    this.recurringPattern,
    this.recurringDays,
  })  : id = id ?? const Uuid().v4(),
        subtasks = subtasks ?? [],
        tags = tags ?? [],
        createdAt = createdAt ?? DateTime.now();

  bool get isCompleted => status == QuestStatus.completed;
  
  int get xpReward {
    int base = difficulty.xpReward;
    return (base * priority.xpMultiplier).round();
  }

  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  void complete() {
    status = QuestStatus.completed;
    completedAt = DateTime.now();
    for (var st in subtasks) {
      st.isCompleted = true;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'notes': notes,
    'difficulty': difficulty.index,
    'category': category.index,
    'status': status.index,
    'priority': priority.index,
    'createdAt': createdAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'dueDate': dueDate?.toIso8601String(),
    'reminderTime': reminderTime?.toIso8601String(),
    'subtasks': subtasks.map((st) => st.toJson()).toList(),
    'tags': tags,
    'attachedHabitId': attachedHabitId,
    'estimatedMinutes': estimatedMinutes,
    'actualMinutes': actualMinutes,
    'isRecurring': isRecurring,
    'recurringPattern': recurringPattern,
    'recurringDays': recurringDays,
  };

  factory Quest.fromJson(Map<String, dynamic> json) => Quest(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    notes: json['notes'],
    difficulty: json['difficulty'] != null ? QuestDifficulty.values[json['difficulty']] : QuestDifficulty.easy,
    category: json['category'] != null ? QuestCategory.values[json['category']] : QuestCategory.mental,
    status: json['status'] != null ? QuestStatus.values[json['status']] : QuestStatus.active,
    priority: json['priority'] != null ? QuestPriority.values[json['priority']] : QuestPriority.normal,
    createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
    dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
    reminderTime: json['reminderTime'] != null ? DateTime.parse(json['reminderTime']) : null,
    subtasks: json['subtasks'] != null 
        ? (json['subtasks'] as List).map((x) => Subtask.fromJson(x)).toList()
        : [],
    tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
    attachedHabitId: json['attachedHabitId'],
    estimatedMinutes: json['estimatedMinutes'],
    actualMinutes: json['actualMinutes'],
    isRecurring: json['isRecurring'] ?? false,
    recurringPattern: json['recurringPattern'],
    recurringDays: json['recurringDays'] != null ? List<int>.from(json['recurringDays']) : null,
  );

  String toJsonString() => jsonEncode(toJson());
  factory Quest.fromJsonString(String s) => Quest.fromJson(jsonDecode(s));
}
