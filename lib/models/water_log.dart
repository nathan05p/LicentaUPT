import 'dart:convert';
import 'package:uuid/uuid.dart';

class WaterLog {
  final String id;
  DateTime loggedAt;
  double amountMl; // Default 250ml per tap
  String drinkType; // water, tea, juice, mead

  WaterLog({
    String? id,
    DateTime? loggedAt,
    this.amountMl = 250.0,
    this.drinkType = 'water',
  })  : id = id ?? const Uuid().v4(),
        loggedAt = loggedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'loggedAt': loggedAt.toIso8601String(),
    'amountMl': amountMl,
    'drinkType': drinkType,
  };

  factory WaterLog.fromJson(Map<String, dynamic> json) => WaterLog(
    id: json['id'],
    loggedAt: DateTime.parse(json['loggedAt']),
    amountMl: (json['amountMl'] as num).toDouble(),
    drinkType: json['drinkType'] ?? 'water',
  );

  String toJsonString() => jsonEncode(toJson());
  factory WaterLog.fromJsonString(String s) => WaterLog.fromJson(jsonDecode(s));
}
