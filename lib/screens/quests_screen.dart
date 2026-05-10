import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../models/quest.dart';
import '../providers/app_provider.dart';
import '../services/audio_service.dart';
import '../widgets/shared/medieval_background.dart';
import '../widgets/shared/glass_card.dart';
import '../widgets/shared/medieval_app_bar.dart';
import '../widgets/shared/bottom_nav_bar.dart';
import '../widgets/shared/section_header.dart';
import 'quest_detail_screen.dart';

class QuestsScreen extends StatefulWidget {
  const QuestsScreen({super.key});
  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen> {
  bool _showCompleted = false;

  void _showAddQuestSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _AddQuestSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: MedievalAppBar(
        title: 'QUEST BOARD',
        rightAction: GestureDetector(
          onTap: () {
            AudioService.instance.playSound('page_transition');
            setState(() => _showCompleted = !_showCompleted);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF140F28).withValues(alpha: 0.6),
              border: Border.all(color: const Color(0x66D4A017)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _showCompleted ? 'ACTIVE' : 'DONE',
              style: const TextStyle(fontFamily: 'Cinzel', color: Color(0xFFD4A017), fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.only(bottom: 24.0, left: 16, right: 16),
        child: BottomNavBar(activeIndex: 1),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddQuestSheet(context),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Color(0xFFD4A017), Color(0xFFF5C842)]),
            boxShadow: [BoxShadow(color: Color(0x66D4A017), blurRadius: 12, spreadRadius: 2)],
          ),
          child: const Icon(Icons.add, color: Color(0xFF1A1208), size: 32),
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
                final quests = _showCompleted ? provider.completedQuests : provider.activeQuests;

                if (quests.isEmpty) {
                  return Center(
                    child: GlassCard(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_showCompleted ? '📜' : '⚔️', style: const TextStyle(fontSize: 64, shadows: [Shadow(color: Color(0xFFF5C842), blurRadius: 20)])),
                          const SizedBox(height: 16),
                          Text(
                            _showCompleted ? 'No completed quests' : 'The quest board awaits',
                            style: const TextStyle(fontFamily: 'Cinzel', fontSize: 18, color: Color(0xFFF5C842)),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _showCompleted ? 'Conquer more challenges.' : 'Your first adventure begins here.',
                            style: const TextStyle(fontFamily: 'Crimson Text', fontStyle: FontStyle.italic, fontSize: 14, color: Color(0xFF9A8460)),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: 0.1),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 120),
                  itemCount: quests.length,
                  itemBuilder: (context, index) {
                    return _QuestCard(quest: quests[index])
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

class _QuestCard extends StatefulWidget {
  final Quest quest;
  const _QuestCard({required this.quest});

  @override
  State<_QuestCard> createState() => _QuestCardState();
}

class _QuestCardState extends State<_QuestCard> {
  bool _bursting = false;
  bool _expanded = false;

  void _completeQuest() async {
    if (widget.quest.isCompleted) return;
    AudioService.instance.playSound('quest_complete');
    setState(() => _bursting = true);

    Future.delayed(const Duration(milliseconds: 600), () async {
      if (!mounted) return;
      final leveledUp = await context.read<AppProvider>().completeQuest(widget.quest.id);
      
      if (!mounted) return;
      _showMedievalToast(context, 'Quest Completed!', '+${widget.quest.xpReward} XP', success: true);
      
      if (leveledUp) {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) _showMedievalToast(context, 'LEVEL UP!', 'Your legend grows...', success: true);
        });
      }
    });
  }

  void _toggleSubtask(int index) {
    setState(() {
      widget.quest.subtasks[index].isCompleted = !widget.quest.subtasks[index].isCompleted;
    });
    context.read<AppProvider>().updateQuest(widget.quest);
  }

  void _openDetail() {
    AudioService.instance.playSound('page_transition');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuestDetailScreen(questId: widget.quest.id)),
    );
  }

  String formatDate(DateTime d) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final time = '${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
    return '${months[d.month - 1]} ${d.day}, $time';
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.quest;
    final priorityColor = q.priority.color;
    final isOverdue = q.isOverdue;
    final cardBorderColor = isOverdue && !q.isCompleted ? const Color(0xFF8B1A1A) : (q.isCompleted ? const Color(0x33D4A017) : const Color(0x88D4A017));
    
    int completedSubtasks = q.subtasks.where((s) => s.isCompleted).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: Key(q.id),
        direction: q.isCompleted ? DismissDirection.startToEnd : DismissDirection.none,
        onDismissed: (_) {
          context.read<AppProvider>().deleteQuest(q.id);
          _showMedievalToast(context, 'Quest Deleted', 'Lost to history.');
        },
        background: GlassCard(
          backgroundColor: const Color(0xFF8B1A1A).withValues(alpha: 0.4),
          borderColor: const Color(0xFFCC3333),
          child: const Align(
            alignment: Alignment.centerLeft,
            child: Icon(Icons.delete_forever, color: Colors.white),
          ),
        ),
        child: GestureDetector(
          onTap: () {
            if (q.subtasks.isNotEmpty || (q.notes != null && q.notes!.isNotEmpty)) {
              setState(() => _expanded = !_expanded);
            } else {
              _openDetail();
            }
          },
          onDoubleTap: _openDetail,
          child: GlassCard(
            padding: const EdgeInsets.all(0),
            borderColor: cardBorderColor,
            backgroundColor: q.isCompleted ? const Color(0x440A0812) : const Color(0xA6140F28),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Priority Bar
                Container(
                  width: q.priority == QuestPriority.low ? 3 : (q.priority == QuestPriority.urgent ? 8 : 5),
                  decoration: BoxDecoration(color: q.isCompleted ? Colors.transparent : priorityColor),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Main Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: q.isCompleted ? null : _completeQuest,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: 28, height: 28,
                                    decoration: BoxDecoration(
                                      color: q.isCompleted || _bursting ? const Color(0xFFD4A017) : const Color(0xFF0D0A1A),
                                      border: Border.all(color: const Color(0xFFD4A017), width: 1.5),
                                      borderRadius: BorderRadius.circular(6),
                                      boxShadow: q.isCompleted || _bursting ? const [BoxShadow(color: Color(0x66D4A017), blurRadius: 8)] : null,
                                    ),
                                    child: q.isCompleted || _bursting ? const Icon(Icons.check, size: 20, color: Color(0xFF1A1208)) : null,
                                  ),
                                  if (_bursting)
                                    ...List.generate(6, (i) {
                                      final angle = (i / 6) * 2 * 3.14159;
                                      return Positioned(
                                        child: Container(
                                          width: 4, height: 4,
                                          decoration: const BoxDecoration(color: Color(0xFFF5C842), shape: BoxShape.circle),
                                        ).animate()
                                         .move(begin: const Offset(0, 0), end: Offset(math.cos(angle) * 30, math.sin(angle) * 30), duration: 500.ms, curve: Curves.easeOutCubic)
                                         .fadeOut(duration: 500.ms),
                                      );
                                    }),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    q.title,
                                    style: TextStyle(
                                      fontFamily: 'Crimson Text',
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: isOverdue && !q.isCompleted ? const Color(0xFFCC3333) : (q.isCompleted ? const Color(0xFF9A8460) : const Color(0xFFE8E0D0)),
                                      decoration: q.isCompleted ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8, runSpacing: 4,
                                    children: [
                                      if (q.dueDate != null) 
                                        Text('⏳ ${formatDate(q.dueDate!)}', 
                                          style: TextStyle(fontFamily: 'Crimson Text', fontSize: 12, color: isOverdue ? const Color(0xFFCC3333) : const Color(0xFF9A8460))),
                                      if (q.subtasks.isNotEmpty)
                                        Text('📋 $completedSubtasks/${q.subtasks.length} steps', 
                                          style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 12, color: Color(0xFF5B9BD5))),
                                    ],
                                  ),
                                  if (q.tags.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6.0),
                                      child: Wrap(
                                        spacing: 4,
                                        children: q.tags.map((t) => Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                          decoration: BoxDecoration(border: Border.all(color: const Color(0x44D4A017)), borderRadius: BorderRadius.circular(4)),
                                          child: Text('#$t', style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 10, color: Color(0xFFD4A017))),
                                        )).toList(),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              '+${q.xpReward} XP',
                              style: TextStyle(fontFamily: 'Press Start 2P', fontSize: 10, color: q.isCompleted ? const Color(0xFF9A8460) : const Color(0xFFF5C842)),
                            ),
                            IconButton(
                              icon: const Icon(Icons.chevron_right, color: Color(0xFF9A8460)),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: _openDetail,
                            ),
                          ],
                        ),
                        // Expanded Content (Subtasks / Notes)
                        if (_expanded && !q.isCompleted) ...[
                          if (q.notes != null && q.notes!.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: const Color(0x330A0812), borderRadius: BorderRadius.circular(8)),
                              child: Text(q.notes!, style: const TextStyle(fontFamily: 'Crimson Text', fontStyle: FontStyle.italic, color: Color(0xFFC8B89A), fontSize: 13)),
                            ),
                          ],
                          if (q.subtasks.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            ...q.subtasks.asMap().entries.map((entry) {
                              int idx = entry.key;
                              Subtask st = entry.value;
                              return GestureDetector(
                                onTap: () => _toggleSubtask(idx),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                                  child: Row(
                                    children: [
                                      Icon(st.isCompleted ? Icons.check_circle : Icons.circle_outlined, color: st.isCompleted ? const Color(0xFFD4A017) : const Color(0xFF9A8460), size: 16),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(st.title, style: TextStyle(fontFamily: 'Crimson Text', color: st.isCompleted ? const Color(0xFF9A8460) : const Color(0xFFE8E0D0), decoration: st.isCompleted ? TextDecoration.lineThrough : null))),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _showMedievalToast(BuildContext context, String title, String subtitle, {bool success = false}) {
  final color = success ? const Color(0xFFD4A017) : const Color(0xFF9A8460);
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
            Icon(success ? Icons.stars : Icons.info_outline, color: color, size: 28),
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

// ─── Add Quest Bottom Sheet ───
class _AddQuestSheet extends StatefulWidget {
  const _AddQuestSheet();
  @override
  State<_AddQuestSheet> createState() => _AddQuestSheetState();
}

class _AddQuestSheetState extends State<_AddQuestSheet> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _tagController = TextEditingController();
  
  QuestDifficulty _difficulty = QuestDifficulty.medium;
  QuestCategory _category = QuestCategory.physical;
  QuestPriority _priority = QuestPriority.normal;
  
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  
  final bool _wantsReminder = false;
  final TimeOfDay? _reminderTime = null;
  
  final int? _estimatedMins = null;
  
  final List<Subtask> _subtasks = [];
  final List<String> _tags = [];

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    
    DateTime? finalDueDate;
    if (_dueDate != null) {
      finalDueDate = DateTime(
        _dueDate!.year, _dueDate!.month, _dueDate!.day,
        _dueTime?.hour ?? 23, _dueTime?.minute ?? 59,
      );
    }
    
    DateTime? finalReminderTime;
    if (_wantsReminder && _reminderTime != null && finalDueDate != null) {
      finalReminderTime = DateTime(
        finalDueDate.year, finalDueDate.month, finalDueDate.day,
        _reminderTime!.hour, _reminderTime!.minute,
      );
    }

    final q = Quest(
      title: title,
      description: "",
      notes: _notesController.text.trim(),
      difficulty: _difficulty,
      category: _category,
      priority: _priority,
      dueDate: finalDueDate,
      reminderTime: finalReminderTime,
      estimatedMinutes: _estimatedMins,
      subtasks: _subtasks,
      tags: _tags,
    );

    context.read<AppProvider>().addQuest(q);
    AudioService.instance.playSound('page_transition');
    Navigator.pop(context);
    _showMedievalToast(context, 'QUEST ACCEPTED', 'Recorded in the annals.');
  }

  void _addTag(String v) {
    if (v.trim().isEmpty) return;
    setState(() {
      if (!_tags.contains(v.trim())) _tags.add(v.trim());
      _tagController.clear();
    });
  }

  Future<void> _pickDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: Color(0xFFD4A017), surface: Color(0xFF140F28), onSurface: Color(0xFFE8E0D0)),
        ),
        child: child!,
      ),
    );
    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 12, minute: 0),
        builder: (context, child) => Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: Color(0xFFD4A017), surface: Color(0xFF140F28)),
          ),
          child: child!,
        ),
      );
      setState(() {
        _dueDate = date;
        _dueTime = time ?? const TimeOfDay(hour: 23, minute: 59);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: const Color(0xFF140F28).withValues(alpha: 0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: const Border(top: BorderSide(color: Color(0xFFD4A017), width: 1.5)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 48, height: 6, decoration: BoxDecoration(color: const Color(0xFFD4A017), borderRadius: BorderRadius.circular(3))),
            const SizedBox(height: 16),
            const Text('FORGE A NEW QUEST', style: TextStyle(fontFamily: 'Cinzel', fontSize: 20, color: Color(0xFFF5C842), fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Basics
                    _buildInput('Quest Title', _titleController),
                    const SizedBox(height: 16),
                    _buildInput('Description / Notes', _notesController, maxLines: 3),
                    const SizedBox(height: 24),

                    // Priority
                    const SectionHeader(title: 'PRIORITY'),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: QuestPriority.values.map((p) {
                        final isSel = _priority == p;
                        return GestureDetector(
                          onTap: () => setState(() => _priority = p),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSel ? p.color.withValues(alpha: 0.2) : Colors.transparent,
                              border: Border.all(color: isSel ? p.color : const Color(0x66D4A017)),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              p == QuestPriority.urgent ? '🔥 URGENT' : (p == QuestPriority.high ? '⬆ HIGH' : (p == QuestPriority.normal ? '➡ NORM' : '⬇ LOW')),
                              style: TextStyle(fontFamily: 'Cinzel', color: isSel ? p.color : const Color(0xFF9A8460), fontSize: 10, fontWeight: isSel ? FontWeight.bold : FontWeight.normal),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Due Date
                    const SectionHeader(title: 'DEADLINE'),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _pickDueDate,
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month, color: Color(0xFFD4A017)),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                _dueDate != null ? 'Due: ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year} at ${_dueTime!.format(context)}' : 'Set a deadline...',
                                style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0), fontSize: 16),
                              ),
                            ),
                            if (_dueDate != null)
                              GestureDetector(
                                onTap: () => setState(() => _dueDate = null),
                                child: const Icon(Icons.close, color: Color(0xFF9A8460), size: 18),
                              )
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Subtasks
                    const SectionHeader(title: 'SUBTASKS'),
                    const SizedBox(height: 12),
                    ..._subtasks.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          children: [
                            const Icon(Icons.circle_outlined, color: Color(0xFF9A8460), size: 16),
                            const SizedBox(width: 8),
                            Expanded(child: Text(entry.value.title, style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0)))),
                            GestureDetector(
                              onTap: () => setState(() => _subtasks.removeAt(entry.key)),
                              child: const Icon(Icons.delete_outline, color: Color(0xFF8B1A1A), size: 18),
                            )
                          ],
                        ),
                      );
                    }),
                    if (_subtasks.length < 10)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: TextField(
                          style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0)),
                          decoration: const InputDecoration(
                            hintText: '+ Add a step...',
                            hintStyle: TextStyle(fontFamily: 'Crimson Text', color: Color(0xFF9A8460)),
                            border: InputBorder.none,
                            icon: Icon(Icons.add, color: Color(0xFFD4A017)),
                          ),
                          onSubmitted: (v) {
                            if (v.trim().isNotEmpty) {
                              setState(() => _subtasks.add(Subtask(title: v.trim())));
                            }
                          },
                        ),
                      ),
                    const SizedBox(height: 24),

                    // Tags
                    const SectionHeader(title: 'TAGS'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8, runSpacing: 8,
                      children: _tags.map((t) => Chip(
                        label: Text('#$t', style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFD4A017))),
                        backgroundColor: const Color(0xFF140F28),
                        side: const BorderSide(color: Color(0x66D4A017)),
                        onDeleted: () => setState(() => _tags.remove(t)),
                        deleteIconColor: const Color(0xFF9A8460),
                      )).toList(),
                    ),
                    TextField(
                      controller: _tagController,
                      style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0)),
                      decoration: const InputDecoration(hintText: 'Add a tag (e.g. work, health) and press enter', hintStyle: TextStyle(color: Color(0xFF9A8460)), border: InputBorder.none),
                      onSubmitted: _addTag,
                    ),
                    const SizedBox(height: 24),
                    
                    // Difficulty & Category
                    const SectionHeader(title: 'DIFFICULTY & CATEGORY'),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: QuestDifficulty.values.map((d) {
                          final isSel = _difficulty == d;
                          return GestureDetector(
                            onTap: () => setState(() => _difficulty = d),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSel ? const Color(0xFFD4A017).withValues(alpha: 0.2) : Colors.transparent,
                                border: Border.all(color: isSel ? const Color(0xFFF5C842) : const Color(0x66D4A017)),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(d.name.toUpperCase(), style: TextStyle(fontFamily: 'Cinzel', color: isSel ? const Color(0xFFF5C842) : const Color(0xFF9A8460), fontSize: 12)),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: QuestCategory.values.map((c) {
                          final isSel = _category == c;
                          return GestureDetector(
                            onTap: () => setState(() => _category = c),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSel ? const Color(0xFF5B9BD5).withValues(alpha: 0.2) : Colors.transparent,
                                border: Border.all(color: isSel ? const Color(0xFF5B9BD5) : const Color(0x665B9BD5)),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text('${c.icon} ${c.name}', style: TextStyle(fontFamily: 'Cinzel', color: isSel ? const Color(0xFF5B9BD5) : const Color(0xFF9A8460), fontSize: 12)),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 120), // padded for scroll space
                  ],
                ),
              ),
            ),
            
            // Floating Submit Button Bottom
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(colors: [Color(0xFFD4A017), Color(0xFFF5C842)]),
                  boxShadow: const [BoxShadow(color: Color(0x66D4A017), blurRadius: 10)],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
                  onPressed: _submit,
                  child: const Center(child: Text('ACCEPT QUEST', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFF1A1208), fontWeight: FontWeight.bold, fontSize: 16))),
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
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0), fontSize: 16),
        cursorColor: const Color(0xFFF5C842),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: TextStyle(color: const Color(0xFF9A8460).withValues(alpha: 0.6)),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
