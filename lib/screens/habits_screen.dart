import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../providers/app_provider.dart';
import '../services/audio_service.dart';
import '../widgets/shared/medieval_background.dart';
import '../widgets/shared/glass_card.dart';
import '../widgets/shared/medieval_app_bar.dart';
import '../widgets/shared/bottom_nav_bar.dart';
import '../widgets/shared/section_header.dart';
import 'habit_detail_screen.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  HabitTimeOfDay? _timeFilter;

  void _showAddHabitSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _AddHabitSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: MedievalAppBar(
        title: '🌿 DAILY RITUALS',
        rightAction: GestureDetector(
          onTap: () {
            AudioService.instance.playSound('page_transition');
            // cycle through filters
            setState(() {
              if (_timeFilter == null) _timeFilter = HabitTimeOfDay.morning;
              else if (_timeFilter == HabitTimeOfDay.morning) _timeFilter = HabitTimeOfDay.afternoon;
              else if (_timeFilter == HabitTimeOfDay.afternoon) _timeFilter = HabitTimeOfDay.evening;
              else if (_timeFilter == HabitTimeOfDay.evening) _timeFilter = HabitTimeOfDay.anytime;
              else _timeFilter = null;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF140F28).withValues(alpha: 0.6),
              border: Border.all(color: const Color(0x664CAF50)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _timeFilter == null ? Icons.filter_alt : Icons.filter_alt_off,
                  size: 14, color: const Color(0xFF4CAF50)
                ),
                const SizedBox(width: 4),
                Text(
                  _timeFilter == null ? 'ALL' : _timeFilter!.name.toUpperCase(),
                  style: const TextStyle(fontFamily: 'Cinzel', color: Color(0xFF4CAF50), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.only(bottom: 24.0, left: 16, right: 16),
        child: BottomNavBar(activeIndex: 3), // 0:Main, 1:Quest, 2:Notes, 3:Habits, 4:Tavern
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddHabitSheet(context),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)]),
            boxShadow: [BoxShadow(color: Color(0x664CAF50), blurRadius: 12, spreadRadius: 2)],
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 32),
        ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 1000.ms),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Stack(
        children: [
          const MedievalBackground(),
          
          SafeArea(
            bottom: false,
            child: Consumer<AppProvider>(
              builder: (context, provider, _) {
                var habits = provider.activeHabits;
                if (_timeFilter != null) {
                  habits = habits.where((h) => h.timeOfDay == _timeFilter).toList();
                }

                if (habits.isEmpty) {
                  return Center(
                    child: GlassCard(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🌿', style: TextStyle(fontSize: 64, shadows: [Shadow(color: Color(0xFF4CAF50), blurRadius: 20)])),
                          const SizedBox(height: 16),
                          Text(
                            _timeFilter == null ? 'Your garden awaits' : 'No rituals for this time',
                            style: const TextStyle(fontFamily: 'Cinzel', fontSize: 18, color: Color(0xFFF5C842)),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Plant your seeds of greatness.',
                            style: TextStyle(fontFamily: 'Crimson Text', fontStyle: FontStyle.italic, fontSize: 14, color: Color(0xFF9A8460)),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: 0.1),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 120),
                  itemCount: habits.length,
                  itemBuilder: (context, index) {
                    return _HabitCard(habit: habits[index])
                      .animate().fadeIn(delay: (index * 80).ms).slideX(begin: 0.1, end: 0);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatefulWidget {
  final Habit habit;
  const _HabitCard({required this.habit});

  @override
  State<_HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<_HabitCard> {
  bool _bouncing = false;

  void _completeHabit() async {
    if (widget.habit.isCompletedToday) return;

    if (widget.habit.habitType == HabitType.binary) {
      AudioService.instance.playSound('habit_complete');
      setState(() => _bouncing = true);
      await context.read<AppProvider>().completeHabitToday(widget.habit.id);
      if (mounted) _showMedievalToast(context, 'Ritual Maintained', '+${widget.habit.xpReward} XP', success: true);
    } else {
      _openDetail(); // Open detail screen to log numeric or timer value
    }
  }

  void _openDetail() {
    AudioService.instance.playSound('page_transition');
    Navigator.push(context, MaterialPageRoute(builder: (_) => HabitDetailScreen(habitId: widget.habit.id)));
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.transparent,
        contentPadding: EdgeInsets.zero,
        content: GlassCard(
          borderColor: const Color(0xFF8B1A1A),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('UPROOT RITUAL?', style: TextStyle(fontFamily: 'Cinzel', fontSize: 20, color: Color(0xFFCC3333))),
              const SizedBox(height: 16),
              const Text('Are you sure you wish to abandon this habit? Your streak will be lost to time.', style: TextStyle(fontFamily: 'Crimson Text', fontSize: 16, color: Color(0xFFE8E0D0)), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('CANCEL', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFF9A8460))),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B1A1A)),
                    onPressed: () {
                      context.read<AppProvider>().deleteHabit(widget.habit.id);
                      Navigator.pop(ctx);
                      _showMedievalToast(context, 'Ritual Uprooted', 'The habit has been removed.');
                    },
                    child: const Text('ABANDON', style: TextStyle(fontFamily: 'Cinzel', color: Colors.white)),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final done = widget.habit.isCompletedToday;
    final streak = widget.habit.currentStreak;
    final progressVal = widget.habit.todayValue;
    final targetVal = widget.habit.targetValue;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: _openDetail,
        onLongPress: _showDeleteDialog,
        child: GlassCard(
          padding: const EdgeInsets.all(12),
          borderColor: done ? const Color(0x664CAF50) : const Color(0x66D4A017),
          backgroundColor: done ? const Color(0x224CAF50) : const Color(0xA6140F28),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Check Button
              GestureDetector(
                onTap: done ? null : _completeHabit,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: done ? const Color(0xFF4CAF50) : const Color(0x44000000),
                    border: Border.all(color: done ? const Color(0xFF81C784) : const Color(0xFFD4A017), width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: done ? const [BoxShadow(color: Color(0x664CAF50), blurRadius: 12)] : null,
                  ),
                  child: Center(
                    child: done
                        ? const Icon(Icons.check, color: Colors.white, size: 28)
                        : (widget.habit.habitType == HabitType.timer
                            ? const Icon(Icons.timer, color: Color(0xFFD4A017))
                            : (widget.habit.habitType == HabitType.numeric
                                ? const Icon(Icons.add, color: Color(0xFFD4A017))
                                : Text(widget.habit.category.icon, style: const TextStyle(fontSize: 20)))),
                  ),
                ).animate(target: _bouncing || done ? 1 : 0)
                 .scaleXY(begin: 1.0, end: 1.1, duration: 200.ms, curve: Curves.easeOut)
                 .then().scaleXY(begin: 1.1, end: 1.0, duration: 200.ms, curve: Curves.bounceOut),
              ),
              
              const SizedBox(width: 16),
              
              // Text Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.habit.title,
                      style: TextStyle(
                        fontFamily: 'Crimson Text',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: done ? const Color(0xFF9A8460) : const Color(0xFFE8E0D0),
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (widget.habit.habitType != HabitType.binary && !done) ...[
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (targetVal != null && targetVal > 0) ? (progressVal / targetVal).clamp(0.0, 1.0) : 0.0,
                          backgroundColor: const Color(0xFF0D0A1A),
                          color: const Color(0xFF4CAF50),
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${progressVal.toStringAsFixed(progressVal.truncateToDouble() == progressVal ? 0 : 1)} / ${targetVal?.toStringAsFixed((targetVal.truncateToDouble() == targetVal) ? 0 : 1) ?? "0"} ${widget.habit.targetUnit}',
                        style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 12, color: Color(0xFF9A8460)),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (streak > 0) ...[
                          _StreakBadge(streak: streak),
                          const SizedBox(width: 8),
                        ],
                        _GlassPillBadge(color: const Color(0xFF5B9BD5), label: widget.habit.timeOfDay.name),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Forward icon
              const Icon(Icons.chevron_right, color: Color(0xFF9A8460)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  final int streak;
  const _StreakBadge({required this.streak});

  @override
  Widget build(BuildContext context) {
    Color color;
    bool pulse = false;
    if (streak <= 2) { color = const Color(0xFF9A8460); }
    else if (streak <= 6) { color = const Color(0xFFFF6B2B); }
    else if (streak <= 13) { color = const Color(0xFFD4A017); }
    else { color = const Color(0xFFF5C842); pulse = true; }

    Widget badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔥', style: TextStyle(fontSize: 10)),
          const SizedBox(width: 4),
          Text('$streak DAYS', style: TextStyle(fontFamily: 'Press Start 2P', fontSize: 8, color: color)),
        ],
      ),
    );

    if (pulse) {
      badge = badge.animate(onPlay: (c) => c.repeat(reverse: true)).custom(
        duration: 1000.ms,
        builder: (context, value, child) => Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.6 * value),
                blurRadius: 16 * value,
              )
            ],
          ),
          child: child,
        ),
      );
    }

    return badge;
  }
}

class _GlassPillBadge extends StatelessWidget {
  final Color color;
  final String label;
  const _GlassPillBadge({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(fontFamily: 'Cinzel', fontSize: 10, color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}

void _showMedievalToast(BuildContext context, String title, String subtitle, {bool success = false}) {
  final color = success ? const Color(0xFF4CAF50) : const Color(0xFF9A8460);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      duration: const Duration(seconds: 3),
      content: GlassCard(
        borderColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(success ? Icons.energy_savings_leaf : Icons.info_outline, color: color, size: 28),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: TextStyle(fontFamily: 'Cinzel', fontSize: 16, color: color, fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 14, color: Color(0xFFE8E0D0))),
              ],
            )
          ],
        ),
      ).animate().slideY(begin: 1.0, end: 0, duration: 400.ms, curve: Curves.easeOutBack),
    ),
  );
}

// ─── Add Habit Bottom Sheet ───
class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet();
  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _whyNoteController = TextEditingController();
  
  HabitCategory _category = HabitCategory.health;
  HabitType _type = HabitType.binary;
  HabitTimeOfDay _timeOfDay = HabitTimeOfDay.anytime;
  
  double _targetVal = 1.0;
  final _targetUnitController = TextEditingController(text: 'times');
  final int _weeklyTarget = 7;

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    
    final h = Habit(
      title: title,
      description: _descController.text.trim(),
      whyNote: _whyNoteController.text.trim(),
      category: _category,
      habitType: _type,
      timeOfDay: _timeOfDay,
      targetValue: _targetVal,
      targetUnit: _targetUnitController.text.trim(),
      weeklyTarget: _weeklyTarget,
    );
    
    context.read<AppProvider>().addHabit(h);
    AudioService.instance.playSound('page_transition');
    Navigator.pop(context);
    _showMedievalToast(context, 'RITUAL PLANTED', 'May your streak grow tall.', success: true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: const Color(0xFF140F28).withValues(alpha: 0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: const Border(top: BorderSide(color: Color(0xFF4CAF50), width: 1.5)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 48, height: 6, decoration: BoxDecoration(color: const Color(0xFF4CAF50), borderRadius: BorderRadius.circular(3))),
            const SizedBox(height: 16),
            const Text('NEW DAILY RITUAL', style: TextStyle(fontFamily: 'Cinzel', fontSize: 20, color: Color(0xFF4CAF50), fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildInput('Ritual Name', _titleController),
                    const SizedBox(height: 12),
                    _buildInput('Why is this important? (optional)', _whyNoteController, maxLines: 2),

                    const SizedBox(height: 24),
                    const SectionHeader(title: 'RITUAL TYPE', titleColor: Color(0xFF4CAF50), accentColor: Color(0xFF2E7D32)),
                    const SizedBox(height: 12),
                    Row(
                      children: HabitType.values.map((t) {
                        final isSel = _type == t;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _type = t),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isSel ? const Color(0xFF4CAF50).withValues(alpha: 0.2) : Colors.transparent,
                                border: Border.all(color: isSel ? const Color(0xFF4CAF50) : const Color(0x664CAF50)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  Icon(t == HabitType.binary ? Icons.check_circle : (t == HabitType.numeric ? Icons.bar_chart : Icons.timer), color: isSel ? const Color(0xFF4CAF50) : const Color(0xFF9A8460)),
                                  const SizedBox(height: 4),
                                  Text(t.name.toUpperCase(), style: TextStyle(fontFamily: 'Cinzel', fontSize: 10, color: isSel ? const Color(0xFF4CAF50) : const Color(0xFF9A8460))),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    
                    if (_type != HabitType.binary) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: GlassCard(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              borderColor: const Color(0x664CAF50),
                              child: TextField(
                                keyboardType: TextInputType.number,
                                style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0), fontSize: 16),
                                decoration: const InputDecoration(hintText: 'Goal', hintStyle: TextStyle(color: Color(0xFF9A8460)), border: InputBorder.none),
                                onChanged: (v) => _targetVal = double.tryParse(v) ?? 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: _buildInput('Unit (mins, pages, ml)', _targetUnitController),
                          ),
                        ],
                      )
                    ],

                    const SizedBox(height: 24),
                    const SectionHeader(title: 'TIME OF DAY', titleColor: Color(0xFF4CAF50), accentColor: Color(0xFF2E7D32)),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: HabitTimeOfDay.values.map((time) {
                          final isSel = _timeOfDay == time;
                          return GestureDetector(
                            onTap: () => setState(() => _timeOfDay = time),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSel ? const Color(0xFF4CAF50).withValues(alpha: 0.2) : Colors.transparent,
                                border: Border.all(color: isSel ? const Color(0xFF4CAF50) : const Color(0x664CAF50)),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(time.name.toUpperCase(), style: TextStyle(fontFamily: 'Cinzel', color: isSel ? const Color(0xFF4CAF50) : const Color(0xFF9A8460), fontSize: 12)),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 24),
                    const SectionHeader(title: 'CATEGORY', titleColor: Color(0xFF4CAF50), accentColor: Color(0xFF2E7D32)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8, runSpacing: 8,
                      children: HabitCategory.values.map((c) {
                        final isSel = _category == c;
                        return GestureDetector(
                          onTap: () => setState(() => _category = c),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSel ? const Color(0xFF4CAF50).withValues(alpha: 0.2) : Colors.transparent,
                              border: Border.all(color: isSel ? const Color(0xFF4CAF50) : const Color(0x664CAF50)),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text('${c.icon} ${c.displayName}', style: TextStyle(fontFamily: 'Cinzel', color: isSel ? const Color(0xFF4CAF50) : const Color(0xFF9A8460), fontSize: 12)),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)]),
                  boxShadow: const [BoxShadow(color: Color(0x664CAF50), blurRadius: 12)],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
                  onPressed: _submit,
                  child: const Center(child: Text('TAKE THE OATH', style: TextStyle(fontFamily: 'Cinzel', color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 2))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController controller, {int maxLines = 1}) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      borderColor: const Color(0x664CAF50),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0), fontSize: 16),
        cursorColor: const Color(0xFF4CAF50),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: TextStyle(color: const Color(0xFF9A8460).withValues(alpha: 0.6)),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
