import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../providers/app_provider.dart';
import '../services/audio_service.dart';
import '../widgets/shared/medieval_background.dart';
import '../widgets/shared/glass_card.dart';
import '../widgets/shared/section_header.dart';

class HabitDetailScreen extends StatefulWidget {
  final String habitId;
  const HabitDetailScreen({super.key, required this.habitId});

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  final _amountController = TextEditingController();

  void _logValue(Habit habit) {
    final v = double.tryParse(_amountController.text);
    if (v != null && v > 0) {
      setState(() {
        habit.todayValue += v;
      });
      context.read<AppProvider>().updateHabit(habit);
      if (habit.targetValue != null && habit.todayValue >= habit.targetValue! && !habit.isCompletedToday) {
        context.read<AppProvider>().completeHabitToday(habit.id);
        AudioService.instance.playSound('habit_complete');
      }
    }
    _amountController.clear();
  }

  void _completeHabitImmediately(Habit habit) {
    if (habit.isCompletedToday) return;
    context.read<AppProvider>().completeHabitToday(habit.id);
    AudioService.instance.playSound('habit_complete');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: GlassCard(
          borderColor: Color(0xFF4CAF50),
          child: Text('Ritual Maintained! +XP', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFF4CAF50))),
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final habit = context.watch<AppProvider>().habits.cast<Habit?>().firstWhere((h) => h?.id == widget.habitId, orElse: () => null);

    if (habit == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: const Center(child: Text('Ritual faded from memory...', style: TextStyle(color: Color(0xFF9A8460), fontFamily: 'Cinzel', fontSize: 18))),
      );
    }

    final isDone = habit.isCompletedToday;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('RITUAL DETAILS', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFF4CAF50), fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF4CAF50)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFF8B1A1A)),
            onPressed: () {
              context.read<AppProvider>().deleteHabit(habit.id);
              Navigator.pop(context);
            },
          )
        ],
      ),
      body: Stack(
        children: [
          const MedievalBackground(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // Header GlassCard
                GlassCard(
                  borderColor: isDone ? const Color(0xFF4CAF50) : const Color(0x884CAF50),
                  backgroundColor: isDone ? const Color(0xFF4CAF50).withValues(alpha: 0.1) : Colors.transparent,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              habit.title,
                              style: TextStyle(fontFamily: 'Cinzel', color: isDone ? const Color(0xFF9A8460) : const Color(0xFFE8E0D0), fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(color: const Color(0xFF4CAF50).withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF4CAF50))),
                            child: Text(habit.timeOfDay.name.toUpperCase(), style: const TextStyle(fontFamily: 'Cinzel', fontSize: 10, color: Color(0xFF4CAF50), fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (habit.description != null && habit.description!.isNotEmpty)
                        Text(habit.description!, style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0), fontSize: 16)),
                      
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12, runSpacing: 8,
                        children: [
                          _StatBadge(icon: Icons.local_fire_department, text: '${habit.currentStreak} DAYS STREAK', color: const Color(0xFFFF6B2B)),
                          _StatBadge(icon: Icons.category, text: habit.category.name.toUpperCase(), color: const Color(0xFF5B9BD5)),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                if (habit.whyNote != null && habit.whyNote!.isNotEmpty) ...[
                  const SectionHeader(title: 'YOUR WHY', titleColor: Color(0xFF4CAF50), accentColor: Color(0xFF2E7D32)),
                  const SizedBox(height: 12),
                  GlassCard(
                    borderColor: const Color(0x664CAF50),
                    child: Text('"${habit.whyNote!}"', style: const TextStyle(fontFamily: 'Crimson Text', fontStyle: FontStyle.italic, color: Color(0xFFC8B89A), fontSize: 16, height: 1.5)),
                  ),
                  const SizedBox(height: 24),
                ],

                // Action Area Based on Type
                const SectionHeader(title: 'TODAY\'S PROGRESS', titleColor: Color(0xFF4CAF50), accentColor: Color(0xFF2E7D32)),
                const SizedBox(height: 12),
                
                if (habit.habitType == HabitType.binary) ...[
                  GlassCard(
                    child: Center(
                      child: isDone
                          ? const Text('RITUAL COMPLETED TODAY', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFF4CAF50), fontSize: 18))
                          : Container(
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)]),
                              ),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
                                onPressed: () => _completeHabitImmediately(habit),
                                child: const Text('MARK COMPLETE', style: TextStyle(fontFamily: 'Cinzel', color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                              ),
                            ),
                    ),
                  )
                ] else ...[
                  // Numeric / Timer Logging
                  GlassCard(
                    child: Column(
                      children: [
                        Text(
                          '${habit.todayValue.toStringAsFixed(1)} / ${habit.targetValue?.toStringAsFixed(1) ?? "0.0"} ${habit.targetUnit}',
                          style: const TextStyle(fontFamily: 'Cinzel', color: Color(0xFFF5C842), fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: (habit.targetValue != null && habit.targetValue! > 0) ? (habit.todayValue / habit.targetValue!).clamp(0.0, 1.0) : 0.0,
                            backgroundColor: const Color(0xFF0D0A1A),
                            color: const Color(0xFF4CAF50),
                            minHeight: 12,
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (!isDone) ...[
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _amountController,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0), fontSize: 18),
                                  textAlign: TextAlign.center,
                                  decoration: InputDecoration(
                                    hintText: 'Enter amount...',
                                    hintStyle: const TextStyle(color: Color(0xFF9A8460)),
                                    filled: true,
                                    fillColor: const Color(0xFF0D0A1A),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Container(
                                height: 56,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: const Color(0xFF4CAF50),
                                ),
                                child: IconButton(
                                  icon: const Icon(Icons.add, color: Colors.white),
                                  onPressed: () => _logValue(habit),
                                ),
                              )
                            ],
                          )
                        ] else ...[
                          const Text('GOAL REACHED', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFF4CAF50), fontSize: 18, fontWeight: FontWeight.bold))
                        ]
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _StatBadge({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0812).withValues(alpha: 0.5),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontFamily: 'Crimson Text', color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
