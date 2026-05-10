import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum HabitFrequency { daily, weekly }
enum HabitCategory { physical, mental, social, creative, financial, spiritual, health }
enum HabitType { binary, numeric, timer }
enum HabitTimeOfDay { morning, afternoon, evening, anytime }

extension HabitTimeOfDayExt on HabitTimeOfDay {
  String get displayName {
    switch (this) {
      case HabitTimeOfDay.morning: return 'Morning';
      case HabitTimeOfDay.afternoon: return 'Afternoon';
      case HabitTimeOfDay.evening: return 'Evening';
      case HabitTimeOfDay.anytime: return 'Anytime';
    }
  }

  String get icon {
    switch (this) {
      case HabitTimeOfDay.morning: return '🌅';
      case HabitTimeOfDay.afternoon: return '☀️';
      case HabitTimeOfDay.evening: return '🌙';
      case HabitTimeOfDay.anytime: return '✨';
    }
  }
}

extension HabitCategoryExt on HabitCategory {
  String get displayName {
    switch (this) {
      case HabitCategory.physical:  return 'Physical';
      case HabitCategory.mental:    return 'Mental';
      case HabitCategory.social:    return 'Social';
      case HabitCategory.creative:  return 'Creative';
      case HabitCategory.financial: return 'Financial';
      case HabitCategory.spiritual: return 'Spiritual';
      case HabitCategory.health:    return 'Health';
    }
  }
  String get icon {
    switch (this) {
      case HabitCategory.physical:  return '⚔️';
      case HabitCategory.mental:    return '📚';
      case HabitCategory.social:    return '🤝';
      case HabitCategory.creative:  return '🎨';
      case HabitCategory.financial: return '💰';
      case HabitCategory.spiritual: return '✨';
      case HabitCategory.health:    return '❤️';
    }
  }
}

class Habit {
  final String id;
  String title;
  String? description;
  HabitCategory category;
  HabitFrequency frequency;
  List<DateTime> completionDates;
  DateTime createdAt;
  bool isArchived;

  double? targetValue;
  String? targetUnit;
  double todayValue;
  HabitType habitType;
  HabitTimeOfDay timeOfDay;
  String? whyNote;
  List<TimeOfDay> reminderTimes;
  int color;
  int weeklyTarget;
  List<String> linkedQuestIds;
  Map<String, double> weeklyData;

  Habit({
    String? id,
    required this.title,
    this.description,
    this.category = HabitCategory.mental,
    this.frequency = HabitFrequency.daily,
    List<DateTime>? completionDates,
    DateTime? createdAt,
    this.isArchived = false,
    this.targetValue,
    this.targetUnit,
    this.todayValue = 0.0,
    this.habitType = HabitType.binary,
    this.timeOfDay = HabitTimeOfDay.anytime,
    this.whyNote,
    List<TimeOfDay>? reminderTimes,
    this.color = 0,
    this.weeklyTarget = 7,
    List<String>? linkedQuestIds,
    Map<String, double>? weeklyData,
  })  : id = id ?? const Uuid().v4(),
        completionDates = completionDates ?? [],
        reminderTimes = reminderTimes ?? [],
        linkedQuestIds = linkedQuestIds ?? [],
        weeklyData = weeklyData ?? {},
        createdAt = createdAt ?? DateTime.now();

  // ─── Streak Calculation ───────────────────────────────────────
  int get currentStreak {
    if (completionDates.isEmpty) return 0;
    
    final sorted = completionDates
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final today = DateTime.now();
    final todayNormalized = DateTime(today.year, today.month, today.day);
    final yesterday = todayNormalized.subtract(const Duration(days: 1));

    // Must have completed today or yesterday to have an active streak
    if (sorted.first != todayNormalized && sorted.first != yesterday) return 0;

    int streak = 0;
    DateTime check = sorted.first;
    for (final date in sorted) {
      if (date == check) {
        streak++;
        check = check.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  int get longestStreak {
    if (completionDates.isEmpty) return 0;
    final sorted = completionDates
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet()
        .toList()
      ..sort();

    int longest = 1, current = 1;
    for (int i = 1; i < sorted.length; i++) {
      final diff = sorted[i].difference(sorted[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > longest) longest = current;
      } else {
        current = 1;
      }
    }
    return longest;
  }

  bool get isCompletedToday {
    final today = DateTime.now();
    return completionDates.any((d) =>
        d.year == today.year && d.month == today.month && d.day == today.day);
  }

  // XP per completion — streak bonus
  int get xpReward {
    final base = 10;
    final streakBonus = (currentStreak * 2).clamp(0, 50);
    return base + streakBonus;
  }

  void completeToday() {
    if (!isCompletedToday) {
      completionDates.add(DateTime.now());
    }
  }

  // ─── Serialization ────────────────────────────────────────────
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category.index,
    'frequency': frequency.index,
    'completionDates': completionDates.map((d) => d.toIso8601String()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'isArchived': isArchived,
    'targetValue': targetValue,
    'targetUnit': targetUnit,
    'todayValue': todayValue,
    'habitType': habitType.index,
    'timeOfDay': timeOfDay.index,
    'whyNote': whyNote,
    'reminderTimes': reminderTimes.map((t) => '${t.hour}:${t.minute}').toList(),
    'color': color,
    'weeklyTarget': weeklyTarget,
    'linkedQuestIds': linkedQuestIds,
    'weeklyData': weeklyData,
  };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    category: json['category'] != null ? HabitCategory.values[json['category']] : HabitCategory.mental,
    frequency: json['frequency'] != null ? HabitFrequency.values[json['frequency']] : HabitFrequency.daily,
    completionDates: json['completionDates'] != null 
      ? (json['completionDates'] as List).map((d) => DateTime.parse(d)).toList()
      : [],
    createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    isArchived: json['isArchived'] ?? false,
    targetValue: json['targetValue'] != null ? (json['targetValue'] as num).toDouble() : null,
    targetUnit: json['targetUnit'],
    todayValue: json['todayValue'] != null ? (json['todayValue'] as num).toDouble() : 0.0,
    habitType: json['habitType'] != null ? HabitType.values[json['habitType']] : HabitType.binary,
    timeOfDay: json['timeOfDay'] != null ? HabitTimeOfDay.values[json['timeOfDay']] : HabitTimeOfDay.anytime,
    whyNote: json['whyNote'],
    reminderTimes: json['reminderTimes'] != null ? (json['reminderTimes'] as List).map((t) {
      final parts = t.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }).toList() : [],
    color: json['color'] ?? 0,
    weeklyTarget: json['weeklyTarget'] ?? 7,
    linkedQuestIds: json['linkedQuestIds'] != null ? List<String>.from(json['linkedQuestIds']) : [],
    weeklyData: json['weeklyData'] != null ? Map<String, double>.from(json['weeklyData']) : {},
  );

  String toJsonString() => jsonEncode(toJson());
  factory Habit.fromJsonString(String s) => Habit.fromJson(jsonDecode(s));
}
