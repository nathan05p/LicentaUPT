import 'dart:convert';

enum CharacterClass {
  warrior,
  mage,
  ranger,
  cleric,
}

extension CharacterClassExtension on CharacterClass {
  String get displayName {
    switch (this) {
      case CharacterClass.warrior: return 'Knight';
      case CharacterClass.mage:    return 'Mage';
      case CharacterClass.ranger:  return 'Ranger';
      case CharacterClass.cleric:  return 'Cleric';
    }
  }

  String get description {
    switch (this) {
      case CharacterClass.warrior:
        return 'Masters of discipline. +20% XP from physical habits & quests.';
      case CharacterClass.mage:
        return 'Seekers of knowledge. +20% XP from learning & reading.';
      case CharacterClass.ranger:
        return 'Free spirits of the wild. +20% XP from health & wellness habits.';
      case CharacterClass.cleric:
        return 'Healers of mind and body. +20% XP from consistency streaks.';
    }
  }

  String get emoji {
    switch (this) {
      case CharacterClass.warrior: return '⚔️';
      case CharacterClass.mage:    return '🔮';
      case CharacterClass.ranger:  return '🏹';
      case CharacterClass.cleric:  return '✝️';
    }
  }

  String get pixelSprite {
    switch (this) {
      case CharacterClass.warrior: return 'assets/images/character_knight.png';
      case CharacterClass.mage:    return 'assets/images/character_mage.png';
      case CharacterClass.ranger:  return 'assets/images/character_ranger.png';
      case CharacterClass.cleric:  return 'assets/images/character_cleric.png';
    }
  }
}

// ─── Kingdom Titles ───────────────────────────────────────────────
String getTitleForLevel(int level) {
  if (level < 5)  return 'Peasant';
  if (level < 10) return 'Squire';
  if (level < 15) return 'Knight';
  if (level < 20) return 'Baron';
  if (level < 25) return 'Count';
  if (level < 30) return 'Duke';
  if (level < 40) return 'King';
  return 'Emperor';
}

String getKingdomStageForLevel(int level) {
  if (level < 5)  return 'Hovel';
  if (level < 10) return 'Village';
  if (level < 15) return 'Town';
  if (level < 20) return 'Keep';
  if (level < 30) return 'Castle';
  if (level < 40) return 'Fortress';
  return 'Empire';
}

// ─── XP Table ─────────────────────────────────────────────────────
int xpRequiredForLevel(int level) {
  // Smooth curve: level 1 = 100xp, grows ~40% per level
  return (100 * (level * level * 0.8 + level * 0.2)).round();
}

// ─── Character Model ──────────────────────────────────────────────
class Character {
  final String id;
  String name;
  CharacterClass characterClass;
  int level;
  int xp;
  int totalXpEarned;
  DateTime createdAt;

  Character({
    required this.id,
    required this.name,
    required this.characterClass,
    this.level = 1,
    this.xp = 0,
    this.totalXpEarned = 0,
    required this.createdAt,
  });

  int get xpForNextLevel => xpRequiredForLevel(level + 1);
  int get xpForCurrentLevel => xpRequiredForLevel(level);
  double get levelProgress => xp / xpForNextLevel;
  String get title => getTitleForLevel(level);
  String get kingdomStage => getKingdomStageForLevel(level);

  // Returns true if leveled up
  bool addXp(int amount) {
    xp += amount;
    totalXpEarned += amount;
    if (xp >= xpForNextLevel) {
      xp -= xpForNextLevel;
      level++;
      return true;
    }
    return false;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'characterClass': characterClass.index,
    'level': level,
    'xp': xp,
    'totalXpEarned': totalXpEarned,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Character.fromJson(Map<String, dynamic> json) => Character(
    id: json['id'],
    name: json['name'],
    characterClass: CharacterClass.values[json['characterClass']],
    level: json['level'],
    xp: json['xp'],
    totalXpEarned: json['totalXpEarned'] ?? 0,
    createdAt: DateTime.parse(json['createdAt']),
  );

  String toJsonString() => jsonEncode(toJson());
  factory Character.fromJsonString(String s) => Character.fromJson(jsonDecode(s));
}
