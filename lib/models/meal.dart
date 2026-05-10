import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum MealTime { morningFeast, middayMeal, eveningBanquet, travelersRation }

extension MealTimeExtension on MealTime {
  String get displayName {
    switch (this) {
      case MealTime.morningFeast:     return 'Morning Feast';
      case MealTime.middayMeal:       return 'Midday Meal';
      case MealTime.eveningBanquet:   return 'Evening Banquet';
      case MealTime.travelersRation:  return "Traveler's Ration";
    }
  }

  String get icon {
    switch (this) {
      case MealTime.morningFeast:     return '🌅';
      case MealTime.middayMeal:       return '☀️';
      case MealTime.eveningBanquet:   return '🌙';
      case MealTime.travelersRation:  return '🎒';
    }
  }
}

MealTime mealTimeFromHour(int hour) {
  if (hour < 11)  return MealTime.morningFeast;
  if (hour < 15)  return MealTime.middayMeal;
  if (hour < 20)  return MealTime.eveningBanquet;
  return MealTime.travelersRation;
}

enum MealMood { great, good, okay, bad }

extension MealMoodExt on MealMood {
  String get icon {
    switch (this) {
      case MealMood.great: return '😊';
      case MealMood.good:  return '🙂';
      case MealMood.okay:  return '😐';
      case MealMood.bad:   return '😕';
    }
  }
}

class MealCourse {
  String name;
  String? portion;
  double? calories;
  double? proteinG;
  double? carbsG;
  double? fatG;

  MealCourse({
    required this.name,
    this.portion,
    this.calories,
    this.proteinG,
    this.carbsG,
    this.fatG,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'portion': portion,
    'calories': calories,
    'proteinG': proteinG,
    'carbsG': carbsG,
    'fatG': fatG,
  };

  factory MealCourse.fromJson(Map<String, dynamic> json) => MealCourse(
    name: json['name'],
    portion: json['portion'],
    calories: json['calories'] != null ? (json['calories'] as num).toDouble() : null,
    proteinG: json['proteinG'] != null ? (json['proteinG'] as num).toDouble() : null,
    carbsG: json['carbsG'] != null ? (json['carbsG'] as num).toDouble() : null,
    fatG: json['fatG'] != null ? (json['fatG'] as num).toDouble() : null,
  );
}

class Meal {
  final String id;
  String name;
  MealTime mealTime;
  DateTime loggedAt;

  double? calories;
  double? proteinG;
  double? carbsG;
  double? fatG;
  double? fiberG;
  double? sugarG;
  double? sodiumMg;
  double? waterMl;

  List<MealCourse> courses;
  int servings;
  String? notes;
  MealMood mood;
  String? photoPath;
  List<String> tags;

  Meal({
    String? id,
    required this.name,
    required this.mealTime,
    DateTime? loggedAt,
    this.calories,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.fiberG,
    this.sugarG,
    this.sodiumMg,
    this.waterMl,
    List<MealCourse>? courses,
    this.servings = 1,
    this.notes,
    this.mood = MealMood.good,
    this.photoPath,
    List<String>? tags,
  })  : id = id ?? const Uuid().v4(),
        loggedAt = loggedAt ?? DateTime.now(),
        courses = courses ?? [],
        tags = tags ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'mealTime': mealTime.index,
    'loggedAt': loggedAt.toIso8601String(),
    'calories': calories,
    'proteinG': proteinG,
    'carbsG': carbsG,
    'fatG': fatG,
    'fiberG': fiberG,
    'sugarG': sugarG,
    'sodiumMg': sodiumMg,
    'waterMl': waterMl,
    'courses': courses.map((c) => c.toJson()).toList(),
    'servings': servings,
    'notes': notes,
    'mood': mood.index,
    'photoPath': photoPath,
    'tags': tags,
  };

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
    id: json['id'],
    name: json['name'],
    mealTime: json['mealTime'] != null ? MealTime.values[json['mealTime']] : MealTime.middayMeal,
    loggedAt: json['loggedAt'] != null ? DateTime.parse(json['loggedAt']) : DateTime.now(),
    calories: json['calories'] != null ? (json['calories'] as num).toDouble() : null,
    proteinG: json['proteinG'] != null ? (json['proteinG'] as num).toDouble() : null,
    carbsG: json['carbsG'] != null ? (json['carbsG'] as num).toDouble() : null,
    fatG: json['fatG'] != null ? (json['fatG'] as num).toDouble() : null,
    fiberG: json['fiberG'] != null ? (json['fiberG'] as num).toDouble() : null,
    sugarG: json['sugarG'] != null ? (json['sugarG'] as num).toDouble() : null,
    sodiumMg: json['sodiumMg'] != null ? (json['sodiumMg'] as num).toDouble() : null,
    waterMl: json['waterMl'] != null ? (json['waterMl'] as num).toDouble() : null,
    courses: json['courses'] != null ? (json['courses'] as List).map((c) => MealCourse.fromJson(c)).toList() : [],
    servings: json['servings'] ?? 1,
    notes: json['notes'],
    mood: json['mood'] != null ? MealMood.values[json['mood']] : MealMood.good,
    photoPath: json['photoPath'],
    tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
  );

  String toJsonString() => jsonEncode(toJson());
  factory Meal.fromJsonString(String s) => Meal.fromJson(jsonDecode(s));
}

class NutritionGoals {
  double dailyCalories;
  double proteinG;
  double carbsG;
  double fatG;
  double waterMl;
  double fiberG;

  NutritionGoals({
    this.dailyCalories = 2000,
    this.proteinG = 50,
    this.carbsG = 250,
    this.fatG = 65,
    this.waterMl = 2000,
    this.fiberG = 25,
  });

  Map<String, dynamic> toJson() => {
    'dailyCalories': dailyCalories,
    'proteinG': proteinG,
    'carbsG': carbsG,
    'fatG': fatG,
    'waterMl': waterMl,
    'fiberG': fiberG,
  };

  factory NutritionGoals.fromJson(Map<String, dynamic> json) => NutritionGoals(
    dailyCalories: json['dailyCalories'] != null ? (json['dailyCalories'] as num).toDouble() : 2000,
    proteinG: json['proteinG'] != null ? (json['proteinG'] as num).toDouble() : 50,
    carbsG: json['carbsG'] != null ? (json['carbsG'] as num).toDouble() : 250,
    fatG: json['fatG'] != null ? (json['fatG'] as num).toDouble() : 65,
    waterMl: json['waterMl'] != null ? (json['waterMl'] as num).toDouble() : 2000,
    fiberG: json['fiberG'] != null ? (json['fiberG'] as num).toDouble() : 25,
  );
}
