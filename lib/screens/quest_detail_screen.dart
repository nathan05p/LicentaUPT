import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/quest.dart';
import '../providers/app_provider.dart';
import '../services/audio_service.dart';
import '../widgets/shared/medieval_background.dart';
import '../widgets/shared/glass_card.dart';
import '../widgets/shared/section_header.dart';

class QuestDetailScreen extends StatefulWidget {
  final String questId;
  const QuestDetailScreen({super.key, required this.questId});

  @override
  State<QuestDetailScreen> createState() => _QuestDetailScreenState();
}

class _QuestDetailScreenState extends State<QuestDetailScreen> {
  final _subtaskController = TextEditingController();

  void _completeQuest(Quest q) async {
    if (q.isCompleted) return;
    AudioService.instance.playSound('quest_complete');
    final leveledUp = await context.read<AppProvider>().completeQuest(q.id);
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: GlassCard(
          borderColor: const Color(0xFFD4A017),
          child: Row(
            children: [
              const Icon(Icons.stars, color: Color(0xFFD4A017)),
              const SizedBox(width: 16),
              Text('+${q.xpReward} XP Earned!', style: const TextStyle(fontFamily: 'Cinzel', color: Color(0xFFD4A017))),
            ],
          ),
        ),
      ),
    );
    if (leveledUp && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          content: GlassCard(
            borderColor: Color(0xFFD4A017),
            child: Text('LEVEL UP!', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFFD4A017))),
          ),
        ),
      );
    }
    Navigator.pop(context); // Go back after completion
  }

  void _addSubtask(Quest q) {
    final v = _subtaskController.text.trim();
    if (v.isEmpty) return;
    setState(() {
      q.subtasks.add(Subtask(title: v));
    });
    context.read<AppProvider>().updateQuest(q);
    _subtaskController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final quest = context.watch<AppProvider>().quests.cast<Quest?>().firstWhere((q) => q?.id == widget.questId, orElse: () => null);

    if (quest == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: const Center(child: Text('Quest lost to the void...', style: TextStyle(color: Color(0xFF9A8460), fontFamily: 'Cinzel', fontSize: 18))),
      );
    }

    String formatDate(DateTime d) {
      const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      final time = '${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
      return '${months[d.month - 1]} ${d.day}, $time';
    }

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('SCROLL OF DETAILS', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFFD4A017), fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFD4A017)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFF8B1A1A)),
            onPressed: () {
              context.read<AppProvider>().deleteQuest(quest.id);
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
                  borderColor: quest.priority.color,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              quest.title,
                              style: TextStyle(
                                fontFamily: 'Cinzel',
                                color: quest.isCompleted ? const Color(0xFF9A8460) : const Color(0xFFF5C842),
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                decoration: quest.isCompleted ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(color: quest.priority.color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12), border: Border.all(color: quest.priority.color)),
                            child: Text(quest.priority.name.toUpperCase(), style: TextStyle(fontFamily: 'Cinzel', fontSize: 10, color: quest.priority.color, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (quest.description != null && quest.description!.isNotEmpty)
                        Text(quest.description!, style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0), fontSize: 16)),
                      
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12, runSpacing: 8,
                        children: [
                          _StatBadge(icon: Icons.star, text: '+${quest.xpReward} XP', color: const Color(0xFFD4A017)),
                          _StatBadge(icon: Icons.category, text: quest.category.name.toUpperCase(), color: const Color(0xFF5B9BD5)),
                          _StatBadge(icon: Icons.bar_chart, text: quest.difficulty.name.toUpperCase(), color: const Color(0xFF4CAF50)),
                          if (quest.dueDate != null)
                            _StatBadge(icon: Icons.calendar_today, text: formatDate(quest.dueDate!), color: quest.isOverdue ? const Color(0xFFCC3333) : const Color(0xFF9A8460)),
                          if (quest.estimatedMinutes != null)
                            _StatBadge(icon: Icons.timer, text: '${quest.estimatedMinutes}m', color: const Color(0xFF9A8460)),
                        ],
                      ),

                      if (quest.tags.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8, runSpacing: 8,
                          children: quest.tags.map((t) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: const Color(0xFF140F28), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0x66D4A017))),
                            child: Text('#$t', style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 12, color: Color(0xFFD4A017))),
                          )).toList(),
                        ),
                      ]
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),

                // Subtasks
                const SectionHeader(title: 'SUBTASKS'),
                const SizedBox(height: 12),
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  child: Column(
                    children: [
                      ...quest.subtasks.asMap().entries.map((entry) {
                        int idx = entry.key;
                        Subtask st = entry.value;
                        return CheckboxListTile(
                          title: Text(st.title, style: TextStyle(fontFamily: 'Crimson Text', color: st.isCompleted ? const Color(0xFF9A8460) : const Color(0xFFE8E0D0), decoration: st.isCompleted ? TextDecoration.lineThrough : null)),
                          value: st.isCompleted,
                          activeColor: const Color(0xFFD4A017),
                          checkColor: Colors.black,
                          side: const BorderSide(color: Color(0xFF9A8460)),
                          onChanged: (v) {
                            setState(() => quest.subtasks[idx].isCompleted = v ?? false);
                            context.read<AppProvider>().updateQuest(quest);
                          },
                          secondary: IconButton(
                            icon: const Icon(Icons.close, color: Color(0x669A8460), size: 16),
                            onPressed: () {
                              setState(() => quest.subtasks.removeAt(idx));
                              context.read<AppProvider>().updateQuest(quest);
                            },
                          ),
                        );
                      }),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                        child: TextField(
                          controller: _subtaskController,
                          style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0)),
                          decoration: const InputDecoration(
                            icon: Icon(Icons.add, color: Color(0xFFD4A017)),
                            hintText: 'Add new subtask...',
                            hintStyle: TextStyle(color: Color(0xFF9A8460)),
                            border: InputBorder.none,
                          ),
                          onSubmitted: (_) => _addSubtask(quest),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                if (quest.notes != null && quest.notes!.isNotEmpty) ...[
                  const SectionHeader(title: 'SCRIBE NOTES'),
                  const SizedBox(height: 12),
                  GlassCard(
                    child: Text(quest.notes!, style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFC8B89A), fontSize: 16, height: 1.5)),
                  ),
                ],

                const SizedBox(height: 48),

                // Complete Button
                if (!quest.isCompleted)
                  Container(
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: const LinearGradient(colors: [Color(0xFFD4A017), Color(0xFFF5C842)]),
                      boxShadow: const [BoxShadow(color: Color(0x66D4A017), blurRadius: 10)],
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
                      onPressed: () => _completeQuest(quest),
                      child: const Center(child: Text('COMPLETE QUEST', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFF1A1208), fontWeight: FontWeight.bold, fontSize: 16))),
                    ),
                  ),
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
