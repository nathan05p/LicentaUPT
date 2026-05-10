import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/character.dart';
import '../models/quest.dart';
import '../models/habit.dart';
import '../models/meal.dart';
import '../models/note.dart';
import '../models/sleep_log.dart';
import '../models/water_log.dart';
import '../models/mood_entry.dart';
import '../services/audio_service.dart';

class AppProvider extends ChangeNotifier {
  Character? _character;
  
  List<Quest> _quests = [];
  List<Habit> _habits = [];
  List<Meal>  _meals  = [];
  List<Note>  _notes  = [];
  List<SleepLog> _sleepLogs = [];
  List<WaterLog> _waterLogs = [];
  List<MoodEntry> _moodEntries = [];
  
  NutritionGoals _nutritionGoals = NutritionGoals();

  bool _isLoading = true;
  bool _soundEnabled = true;
  bool _onboardingDone = false;
  bool _isDeveloperMode = false;
  String? _lastLevelUpMessage;
  
  final Set<String> _nutritionXpAwardedDates = {};

  Character? get character => _character;
  List<Quest> get quests   => _quests;
  List<Habit> get habits   => _habits;
  List<Meal>  get meals    => _meals;
  List<Note>  get notes    => _notes;
  List<SleepLog> get sleepLogs => _sleepLogs;
  List<WaterLog> get waterLogs => _waterLogs;
  List<MoodEntry> get moodEntries => _moodEntries;
  NutritionGoals get nutritionGoals => _nutritionGoals;

  bool get isLoading       => _isLoading;
  bool get soundEnabled    => _soundEnabled;
  bool get onboardingDone  => _onboardingDone;
  bool get hasCharacter    => _character != null;
  bool get isDeveloperMode => _isDeveloperMode;
  String? get lastLevelUpMessage => _lastLevelUpMessage;

  List<Quest> get activeQuests => _quests.where((q) => q.status == QuestStatus.active).toList();
  List<Quest> get completedQuests => _quests.where((q) => q.status == QuestStatus.completed).toList();
  List<Habit> get activeHabits => _habits.where((h) => !h.isArchived).toList();

  double getTodayWaterTotal() {
    final today = DateTime.now();
    return _waterLogs
        .where((w) => w.loggedAt.year == today.year && w.loggedAt.month == today.month && w.loggedAt.day == today.day)
        .fold(0.0, (sum, w) => sum + w.amountMl);
  }

  MoodEntry? getTodayMood() {
    final today = DateTime.now();
    try {
      return _moodEntries.firstWhere((m) => 
        m.timestamp.year == today.year && m.timestamp.month == today.month && m.timestamp.day == today.day);
    } catch (_) {
      return null;
    }
  }

  SleepLog? getLastSleep() {
    if (_sleepLogs.isEmpty) return null;
    return _sleepLogs.reduce((a, b) => a.date.isAfter(b.date) ? a : b);
  }

  List<Meal> getMealsForDate(DateTime date) => _meals
      .where((m) => m.loggedAt.year == date.year && m.loggedAt.month == date.month && m.loggedAt.day == date.day)
      .toList()
    ..sort((a, b) => a.loggedAt.compareTo(b.loggedAt));

  double getTodayCalories() {
    final meals = getMealsForDate(DateTime.now());
    return meals.fold(0.0, (sum, m) => sum + (m.calories ?? 0.0));
  }

  Map<String, double> getTodayMacros() {
    final meals = getMealsForDate(DateTime.now());
    return {
      'protein': meals.fold(0.0, (sum, m) => sum + (m.proteinG ?? 0.0)),
      'carbs': meals.fold(0.0, (sum, m) => sum + (m.carbsG ?? 0.0)),
      'fat': meals.fold(0.0, (sum, m) => sum + (m.fatG ?? 0.0)),
    };
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    _resetMemory();

    final charJson = prefs.getString('character');
    if (charJson != null) {
      try { _character = Character.fromJsonString(charJson); } catch (e) { debugPrint(e.toString()); }
    }

    final questsJson = prefs.getString('quests');
    if (questsJson != null) {
      try { _quests = (jsonDecode(questsJson) as List).map((q) => Quest.fromJson(q)).toList(); } catch (e) { debugPrint(e.toString()); }
    }

    final habitsJson = prefs.getString('habits');
    if (habitsJson != null) {
      try { _habits = (jsonDecode(habitsJson) as List).map((h) => Habit.fromJson(h)).toList(); } catch (e) { debugPrint(e.toString()); }
    }

    final mealsJson = prefs.getString('meals');
    if (mealsJson != null) {
      try { _meals = (jsonDecode(mealsJson) as List).map((m) => Meal.fromJson(m)).toList(); } catch (e) { debugPrint(e.toString()); }
    }

    final notesJson = prefs.getString('notes');
    if (notesJson != null) {
      try { _notes = (jsonDecode(notesJson) as List).map((n) => Note.fromJson(n)).toList(); } catch (e) { debugPrint(e.toString()); }
    }

    final sleepLogsJson = prefs.getString('sleep_logs');
    if (sleepLogsJson != null) {
      try { _sleepLogs = (jsonDecode(sleepLogsJson) as List).map((s) => SleepLog.fromJson(s)).toList(); } catch (e) { debugPrint(e.toString()); }
    }

    final waterLogsJson = prefs.getString('water_logs');
    if (waterLogsJson != null) {
      try { _waterLogs = (jsonDecode(waterLogsJson) as List).map((w) => WaterLog.fromJson(w)).toList(); } catch (e) { debugPrint(e.toString()); }
    }

    final moodEntriesJson = prefs.getString('mood_entries');
    if (moodEntriesJson != null) {
      try { _moodEntries = (jsonDecode(moodEntriesJson) as List).map((m) => MoodEntry.fromJson(m)).toList(); } catch (e) { debugPrint(e.toString()); }
    }

    final nutGoalsJson = prefs.getString('nutrition_goals');
    if (nutGoalsJson != null) {
      try { _nutritionGoals = NutritionGoals.fromJson(jsonDecode(nutGoalsJson)); } catch (e) { debugPrint(e.toString()); }
    }

    final nutDates = prefs.getStringList('nutritionXpDates') ?? [];
    _nutritionXpAwardedDates.addAll(nutDates);

    _soundEnabled = prefs.getBool('soundEnabled') ?? true;
    _onboardingDone = prefs.getBool('onboarding_done') ?? false;
    _isDeveloperMode = prefs.getBool('isDeveloperMode') ?? false;
    AudioService.instance.setSoundEnabled(_soundEnabled);
    
    _isLoading = false;
    notifyListeners();
  }

  void _resetMemory() {
    _character = null;
    _quests = [];
    _habits = [];
    _meals = [];
    _notes = [];
    _sleepLogs = [];
    _waterLogs = [];
    _moodEntries = [];
    _nutritionGoals = NutritionGoals();
    _nutritionXpAwardedDates.clear();
    _lastLevelUpMessage = null;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    if (_character != null) {
      await prefs.setString('character', _character!.toJsonString());
    } else {
      await prefs.remove('character');
    }
    
    await prefs.setString('quests', jsonEncode(_quests.map((q) => q.toJson()).toList()));
    await prefs.setString('habits', jsonEncode(_habits.map((h) => h.toJson()).toList()));
    await prefs.setString('meals', jsonEncode(_meals.map((m) => m.toJson()).toList()));
    await prefs.setString('notes', jsonEncode(_notes.map((n) => n.toJson()).toList()));
    await prefs.setString('sleep_logs', jsonEncode(_sleepLogs.map((s) => s.toJson()).toList()));
    await prefs.setString('water_logs', jsonEncode(_waterLogs.map((w) => w.toJson()).toList()));
    await prefs.setString('mood_entries', jsonEncode(_moodEntries.map((m) => m.toJson()).toList()));
    await prefs.setString('nutrition_goals', jsonEncode(_nutritionGoals.toJson()));
    await prefs.setStringList('nutritionXpDates', _nutritionXpAwardedDates.toList());
    await prefs.setBool('isDeveloperMode', _isDeveloperMode);
    await prefs.setBool('onboarding_done', _onboardingDone);
  }

  Future<void> createCharacter({required String name, required CharacterClass characterClass}) async {
    _character = Character(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      characterClass: characterClass,
      createdAt: DateTime.now(),
    );
    await _save();
    notifyListeners();
  }

  Future<bool> _awardXp(int amount) async {
    if (_character == null) return false;
    final todayMood = getTodayMood();
    int trueAmount = amount;
    if (todayMood != null) {
      if (todayMood.score == 5) trueAmount = (amount * 1.1).round();
      if (todayMood.score == 1) trueAmount = (amount * 1.2).round();
    }
    final didLevelUp = _character!.addXp(trueAmount);
    if (didLevelUp) {
      _lastLevelUpMessage = '⚔️ LEVEL UP! You are now ${_character!.title}!';
      AudioService.instance.playSound('level_up');
    } else {
      AudioService.instance.playSound('xp_gain');
    }
    await _save();
    notifyListeners();
    return didLevelUp;
  }

  // ─── DEVELOPER OVERRIDES ───
  Future<void> devAwardXp(int amount) async {
    if (_character == null) return;
    _character!.addXp(amount);
    await _save();
    notifyListeners();
  }

  Future<void> devSetLevel(int level) async {
    if (_character == null) return;
    _character!.level = level;
    _character!.xp = 0;
    await _save();
    notifyListeners();
  }

  Future<void> devResetOnboarding() async {
    _onboardingDone = false;
    await _save();
    notifyListeners();
  }

  void toggleDeveloperMode() {
    _isDeveloperMode = !_isDeveloperMode;
    _save();
    notifyListeners();
  }

  void clearLevelUpMessage() {
    _lastLevelUpMessage = null;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    await _save();
    notifyListeners();
  }

  // Quests
  Future<void> addQuest(Quest quest) async {
    _quests.insert(0, quest);
    await _save();
    notifyListeners();
  }
  Future<void> updateQuest(Quest quest) async {
    final idx = _quests.indexWhere((q) => q.id == quest.id);
    if (idx != -1) {
      _quests[idx] = quest;
      await _save();
      notifyListeners();
    }
  }
  Future<bool> completeQuest(String questId) async {
    final index = _quests.indexWhere((q) => q.id == questId);
    if (index == -1) return false;
    _quests[index].complete();
    final xp = _quests[index].xpReward;
    await _save();
    notifyListeners();
    return await _awardXp(xp);
  }
  Future<void> deleteQuest(String questId) async {
    _quests.removeWhere((q) => q.id == questId);
    await _save();
    notifyListeners();
  }

  // Habits
  Future<void> addHabit(Habit habit) async {
    _habits.insert(0, habit);
    await _save();
    notifyListeners();
  }
  Future<void> updateHabit(Habit habit) async {
    final idx = _habits.indexWhere((h) => h.id == habit.id);
    if (idx != -1) {
      _habits[idx] = habit;
      await _save();
      notifyListeners();
    }
  }
  Future<bool> completeHabitToday(String habitId) async {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index == -1) return false;
    if (_habits[index].isCompletedToday) return false;
    final xp = _habits[index].xpReward;
    _habits[index].completeToday();
    await _save();
    notifyListeners();
    return await _awardXp(xp);
  }
  Future<void> deleteHabit(String habitId) async {
    _habits.removeWhere((h) => h.id == habitId);
    await _save();
    notifyListeners();
  }

  // Meals
  Future<void> addMeal(Meal meal) async {
    _meals.insert(0, meal);
    await _save();
    notifyListeners();
    await _checkNutritionGoal(meal.loggedAt);
  }
  Future<void> deleteMeal(String mealId) async {
    _meals.removeWhere((m) => m.id == mealId);
    await _save();
    notifyListeners();
  }
  Future<void> updateNutritionGoals(NutritionGoals goals) async {
    _nutritionGoals = goals;
    await _save();
    notifyListeners();
  }
  Future<void> _checkNutritionGoal(DateTime date) async {
    final dateKey = '${date.year}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}';
    if (_nutritionXpAwardedDates.contains(dateKey)) return;
    final totalCal = getMealsForDate(date).fold<double>(0.0, (sum, m) => sum + (m.calories ?? 0.0));
    if (totalCal >= _nutritionGoals.dailyCalories * 0.8) {
      _nutritionXpAwardedDates.add(dateKey);
      await _awardXp(50);
    }
  }

  // Notes
  Future<void> addNote(Note note) async {
    _notes.insert(0, note);
    _sortNotes();
    await _save();
    notifyListeners();
  }
  Future<void> updateNote(Note note) async {
    final idx = _notes.indexWhere((n) => n.id == note.id);
    if (idx != -1) {
      _notes[idx] = note;
      _notes[idx].updatedAt = DateTime.now();
      _sortNotes();
      await _save();
      notifyListeners();
    }
  }
  Future<void> deleteNote(String noteId) async {
    _notes.removeWhere((n) => n.id == noteId);
    await _save();
    notifyListeners();
  }
  void _sortNotes() {
    _notes.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }

  Future<bool> addSleep(SleepLog log) async {
    _sleepLogs.add(log);
    await _save();
    notifyListeners();
    return await _awardXp(15);
  }
  Future<void> addWater({double amountMl = 250.0, String drinkType = 'water'}) async {
    _waterLogs.add(WaterLog(amountMl: amountMl, drinkType: drinkType));
    await _save();
    notifyListeners();
  }
  Future<void> addMood(MoodEntry entry) async {
    _moodEntries.add(entry);
    await _save();
    notifyListeners();
  }
  Future<void> toggleSound() async {
    _soundEnabled = !_soundEnabled;
    AudioService.instance.setSoundEnabled(_soundEnabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('soundEnabled', _soundEnabled);
    notifyListeners();
  }
}
