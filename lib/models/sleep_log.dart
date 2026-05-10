import 'dart:convert';
import 'package:uuid/uuid.dart';

class SleepLog {
  final String id;
  DateTime bedtime;
  DateTime wakeTime;
  double? quality; // 1-5 self-reported
  String? notes;
  DateTime date; // the reference date for the night (e.g., date they woke up)

  SleepLog({
    String? id,
    required this.bedtime,
    required this.wakeTime,
    this.quality,
    this.notes,
    DateTime? date,
  })  : id = id ?? const Uuid().v4(),
        date = date ?? DateTime(wakeTime.year, wakeTime.month, wakeTime.day);

  Duration get duration => wakeTime.difference(bedtime);
  
  bool get isGoodSleep => duration.inHours >= 7 && quality != null && quality! >= 3;

  Map<String, dynamic> toJson() => {
    'id': id,
    'bedtime': bedtime.toIso8601String(),
    'wakeTime': wakeTime.toIso8601String(),
    'quality': quality,
    'notes': notes,
    'date': date.toIso8601String(),
  };

  factory SleepLog.fromJson(Map<String, dynamic> json) => SleepLog(
    id: json['id'],
    bedtime: DateTime.parse(json['bedtime']),
    wakeTime: DateTime.parse(json['wakeTime']),
    quality: json['quality'] != null ? (json['quality'] as num).toDouble() : null,
    notes: json['notes'],
    date: json['date'] != null ? DateTime.parse(json['date']) : null,
  );

  String toJsonString() => jsonEncode(toJson());
  factory SleepLog.fromJsonString(String s) => SleepLog.fromJson(jsonDecode(s));
}
