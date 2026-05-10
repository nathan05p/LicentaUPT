import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../providers/app_provider.dart';
import '../services/audio_service.dart';
import '../widgets/shared/medieval_background.dart';
import '../widgets/shared/glass_card.dart';
import '../widgets/shared/medieval_app_bar.dart';
import '../widgets/shared/bottom_nav_bar.dart';
import '../widgets/shared/section_header.dart';
import '../widgets/shared/medieval_search_bar.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _searchQuery = '';
  NoteCategory? _categoryFilter;

  void _showAddNoteSheet(BuildContext context, {Note? existingNote}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _AddNoteSheet(note: existingNote),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: const MedievalAppBar(title: '📜 THE CHRONICLES'),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.only(bottom: 24.0, left: 16, right: 16),
        child: BottomNavBar(activeIndex: 2), // Notes is index 2
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddNoteSheet(context),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Color(0xFF5B9BD5), Color(0xFF2E86C1)]),
            boxShadow: [BoxShadow(color: Color(0x665B9BD5), blurRadius: 12, spreadRadius: 2)],
          ),
          child: const Icon(Icons.edit, color: Colors.white, size: 28),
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
                var notes = provider.notes;
                
                // Filtering
                if (_searchQuery.isNotEmpty) {
                  final sq = _searchQuery.toLowerCase();
                  notes = notes.where((n) => n.title.toLowerCase().contains(sq) || n.content.toLowerCase().contains(sq)).toList();
                }
                if (_categoryFilter != null) {
                  notes = notes.where((n) => n.category == _categoryFilter).toList();
                }

                // Sorting: Pinned first, then newest
                notes.sort((a, b) {
                  if (a.isPinned && !b.isPinned) return -1;
                  if (!a.isPinned && b.isPinned) return 1;
                  return b.updatedAt.compareTo(a.updatedAt);
                });

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: MedievalSearchBar(
                        hint: 'Search the archives...',
                        onChanged: (q) => setState(() => _searchQuery = q),
                        onSearch: (q) => setState(() => _searchQuery = q),
                        onFilterTap: () {
                          AudioService.instance.playSound('page_transition');
                          setState(() {
                            if (_categoryFilter == null) _categoryFilter = NoteCategory.journal;
                            else if (_categoryFilter == NoteCategory.journal) _categoryFilter = NoteCategory.idea;
                            else if (_categoryFilter == NoteCategory.idea) _categoryFilter = NoteCategory.reflection;
                            else if (_categoryFilter == NoteCategory.reflection) _categoryFilter = NoteCategory.learning;
                            else if (_categoryFilter == NoteCategory.learning) _categoryFilter = NoteCategory.plan;
                            else _categoryFilter = null;
                          });
                        },
                      ),
                    ),
                    if (_categoryFilter != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            Text(
                              'FILTER: ${_categoryFilter!.name.toUpperCase()}',
                              style: const TextStyle(fontFamily: 'Cinzel', color: Color(0xFF5B9BD5), fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.close, color: Color(0xFF9A8460), size: 16),
                              onPressed: () => setState(() => _categoryFilter = null),
                            )
                          ],
                        ),
                      ),
                    
                    Expanded(
                      child: notes.isEmpty
                          ? Center(
                              child: GlassCard(
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('🪶', style: TextStyle(fontSize: 64, shadows: [Shadow(color: Color(0xFF5B9BD5), blurRadius: 20)])),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'The pages are blank',
                                      style: TextStyle(fontFamily: 'Cinzel', fontSize: 18, color: Color(0xFF5B9BD5)),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Pen your first entry.',
                                      style: TextStyle(fontFamily: 'Crimson Text', fontStyle: FontStyle.italic, fontSize: 14, color: Color(0xFF9A8460)),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn().slideY(begin: 0.1),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                              itemCount: notes.length,
                              itemBuilder: (context, index) {
                                return _NoteCard(
                                  note: notes[index],
                                  onTap: () => _showAddNoteSheet(context, existingNote: notes[index]),
                                ).animate().fadeIn(delay: (index * 80).ms).slideX(begin: 0.05, end: 0);
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;

  const _NoteCard({required this.note, required this.onTap});

  @override
  Widget build(BuildContext context) {
    String md(DateTime d) {
      const ms = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${ms[d.month - 1]} ${d.day}';
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          borderColor: note.color.color.withValues(alpha: 0.5),
          backgroundColor: note.color.color.withValues(alpha: 0.1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      note.title,
                      style: const TextStyle(fontFamily: 'Cinzel', fontSize: 18, color: Color(0xFFE8E0D0), fontWeight: FontWeight.bold),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (note.isPinned)
                    const Icon(Icons.push_pin, size: 16, color: Color(0xFFD4A017)),
                ],
              ),
              const SizedBox(height: 8),
              if (note.content.isNotEmpty) ...[
                Text(
                  note.content,
                  style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 14, color: Color(0xFFC8B89A), height: 1.4),
                  maxLines: 3, overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF140F28),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0x33E8E0D0)),
                    ),
                    child: Text(note.category.name.toUpperCase(), style: const TextStyle(fontFamily: 'Cinzel', fontSize: 9, color: Color(0xFF9A8460))),
                  ),
                  if (note.moodScore != null) ...[
                    const SizedBox(width: 8),
                    Text(['🌑','🌘','🌗','🌖','🌕'][((note.moodScore!-1).clamp(0, 4)).toInt()], style: const TextStyle(fontSize: 12)),
                  ],
                  const Spacer(),
                  Text(md(note.updatedAt), style: const TextStyle(fontFamily: 'Press Start 2P', fontSize: 8, color: Color(0xFF9A8460))),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Add/Edit Note Bottom Sheet ───
class _AddNoteSheet extends StatefulWidget {
  final Note? note;
  const _AddNoteSheet({this.note});
  
  @override
  State<_AddNoteSheet> createState() => _AddNoteSheetState();
}

class _AddNoteSheetState extends State<_AddNoteSheet> {
  late TextEditingController _titleCtrl;
  late TextEditingController _contentCtrl;
  
  NoteCategory _category = NoteCategory.journal;
  NoteColor _color = NoteColor.parchment;
  bool _isPinned = false;
  int? _moodScore;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.note?.title ?? '');
    _contentCtrl = TextEditingController(text: widget.note?.content ?? '');
    if (widget.note != null) {
      _category = widget.note!.category;
      _color = widget.note!.color;
      _isPinned = widget.note!.isPinned;
      _moodScore = widget.note!.moodScore;
    }
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;
    
    if (widget.note == null) {
      final n = Note(
        title: title,
        content: _contentCtrl.text.trim(),
        category: _category,
        color: _color,
        isPinned: _isPinned,
        moodScore: _moodScore,
      );
      context.read<AppProvider>().addNote(n);
    } else {
      final n = Note(
        id: widget.note!.id,
        title: title,
        content: _contentCtrl.text.trim(),
        category: _category,
        color: _color,
        isPinned: _isPinned,
        moodScore: _moodScore,
        createdAt: widget.note!.createdAt,
        updatedAt: DateTime.now(),
      );
      context.read<AppProvider>().updateNote(n);
    }
    
    AudioService.instance.playSound('page_transition');
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.transparent, elevation: 0,
        content: GlassCard(borderColor: Color(0xFF5B9BD5), child: Text('CHRONICLE INKED', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFF5B9BD5)))),
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.95,
      decoration: BoxDecoration(
        color: const Color(0xFF140F28).withValues(alpha: 0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: _color.color, width: 1.5)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            Center(child: Container(width: 48, height: 6, decoration: BoxDecoration(color: _color.color, borderRadius: BorderRadius.circular(3)))),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('PEN A CHRONICLE', style: TextStyle(fontFamily: 'Cinzel', fontSize: 18, color: Color(0xFFE8E0D0), fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: Icon(_isPinned ? Icons.push_pin : Icons.push_pin_outlined, color: _isPinned ? const Color(0xFFD4A017) : const Color(0xFF9A8460)),
                    onPressed: () => setState(() => _isPinned = !_isPinned),
                  )
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _titleCtrl,
                      style: const TextStyle(fontFamily: 'Cinzel', color: Color(0xFFE8E0D0), fontSize: 24, fontWeight: FontWeight.bold),
                      cursorColor: _color.color,
                      decoration: const InputDecoration(hintText: 'Title...', hintStyle: TextStyle(color: Color(0x669A8460)), border: InputBorder.none),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _contentCtrl,
                      style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFC8B89A), fontSize: 16, height: 1.5),
                      cursorColor: _color.color,
                      maxLines: null,
                      minLines: 8,
                      decoration: const InputDecoration(hintText: 'Write your legend...', hintStyle: TextStyle(color: Color(0x449A8460)), border: InputBorder.none),
                    ),
                    
                    const SizedBox(height: 24),
                    const SectionHeader(title: 'CATEGORY', titleColor: Color(0xFFE8E0D0), accentColor: Color(0xFF9A8460)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8, runSpacing: 8,
                      children: NoteCategory.values.map((c) {
                        final isSel = _category == c;
                        return GestureDetector(
                          onTap: () => setState(() => _category = c),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSel ? const Color(0xFF5B9BD5).withValues(alpha: 0.2) : Colors.transparent,
                              border: Border.all(color: isSel ? const Color(0xFF5B9BD5) : const Color(0x449A8460)),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(c.name.toUpperCase(), style: TextStyle(fontFamily: 'Cinzel', color: isSel ? const Color(0xFF5B9BD5) : const Color(0xFF9A8460), fontSize: 11)),
                          ),
                        );
                      }).toList(),
                    ),
                    
                    const SizedBox(height: 24),
                    const SectionHeader(title: 'MOOD (Optional)', titleColor: Color(0xFFE8E0D0), accentColor: Color(0xFF9A8460)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(5, (index) {
                        final score = index + 1;
                        final isSel = _moodScore == score;
                        final emojis = ['🌑','🌘','🌗','🌖','🌕'];
                        return GestureDetector(
                          onTap: () => setState(() => _moodScore = _moodScore == score ? null : score),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSel ? const Color(0xFF5B9BD5).withValues(alpha: 0.2) : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(color: isSel ? const Color(0xFF5B9BD5) : const Color(0x669A8460)),
                            ),
                            child: Text(emojis[index], style: const TextStyle(fontSize: 24)),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 24),
                    const SectionHeader(title: 'PARCHMENT COLOR', titleColor: Color(0xFFE8E0D0), accentColor: Color(0xFF9A8460)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      children: NoteColor.values.map((c) {
                        final isSel = _color == c;
                        return GestureDetector(
                          onTap: () => setState(() => _color = c),
                          child: Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: c.color,
                              shape: BoxShape.circle,
                              border: Border.all(color: isSel ? Colors.white : Colors.transparent, width: 2),
                              boxShadow: isSel ? [BoxShadow(color: c.color.withValues(alpha: 0.5), blurRadius: 8)] : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    
                    const SizedBox(height: 32),
                    if (widget.note != null) ...[
                      Center(
                        child: TextButton.icon(
                          onPressed: () {
                            context.read<AppProvider>().deleteNote(widget.note!.id);
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.delete, color: Color(0xFF8B1A1A)),
                          label: const Text('BURN SCRAP', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFF8B1A1A))),
                        ),
                      ),
                    ],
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
                  gradient: const LinearGradient(colors: [Color(0xFF2E86C1), Color(0xFF5B9BD5)]),
                  boxShadow: const [BoxShadow(color: Color(0x665B9BD5), blurRadius: 12)],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
                  onPressed: _submit,
                  child: const Center(child: Text('SEAL CHRONICLE', style: TextStyle(fontFamily: 'Cinzel', color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 2))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
