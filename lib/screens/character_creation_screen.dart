import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../models/character.dart';
import '../providers/app_provider.dart';
import '../services/audio_service.dart';
import '../widgets/shared/glass_card.dart';
import '../widgets/shared/section_header.dart';
import '../widgets/shared/hero_sprite.dart';
import '../widgets/shared/medieval_background.dart';
import 'main_hall_screen.dart';

class CharacterCreationScreen extends StatefulWidget {
  const CharacterCreationScreen({super.key});

  @override
  State<CharacterCreationScreen> createState() => _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  final _nameController = TextEditingController();
  CharacterClass _selectedClass = CharacterClass.warrior;
  bool _isCreating = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _createCharacter() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      AudioService.instance.playSound('error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          content: GlassCard(
            borderColor: const Color(0xFF8B1A1A),
            backgroundColor: const Color(0xFF1A1535).withValues(alpha: 0.9),
            child: const Text(
              'A legend requires a name, brave soul.',
              style: TextStyle(fontFamily: 'Cinzel', color: Colors.white, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
      return;
    }

    setState(() => _isCreating = true);
    await context.read<AppProvider>().createCharacter(
      name: name,
      characterClass: _selectedClass,
    );

    if (mounted) {
      AudioService.instance.playSound('page_transition');
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const MainHallScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Immersive Background
          const MedievalBackground(
            imagePath: 'assets/images/background-withPeople.png',
            opacity: 0.6,
          ),

          // 2. Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'FORGE YOUR IDENTITY',
                    style: TextStyle(
                      fontFamily: 'Cinzel',
                      fontSize: 12,
                      color: Color(0xFFF5C842),
                      letterSpacing: 4,
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate().fadeIn().tracking(begin: 10, end: 4),
                  
                  const SizedBox(height: 16),
                  
                  // Name Input Section
                  GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: TextField(
                      controller: _nameController,
                      style: const TextStyle(fontFamily: 'Cinzel', color: Colors.white, fontSize: 20),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: 'NAME YOUR HERO',
                        hintStyle: TextStyle(
                          fontFamily: 'Cinzel', 
                          color: Colors.white.withValues(alpha: 0.3), 
                          fontSize: 16,
                          letterSpacing: 2,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 40),
                  const SectionHeader(title: 'CHOOSE YOUR PATH'),
                  const SizedBox(height: 20),

                  // Class Selection Grid/List
                  ...CharacterClass.values.map((cls) {
                    final isSelected = _selectedClass == cls;
                    return GestureDetector(
                      onTap: () {
                        AudioService.instance.playSound('page_transition');
                        setState(() => _selectedClass = cls);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(bottom: 16),
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          borderColor: isSelected ? const Color(0xFFF5C842) : Colors.white.withValues(alpha: 0.1),
                          backgroundColor: isSelected 
                              ? const Color(0xFFF5C842).withValues(alpha: 0.1) 
                              : Colors.black.withValues(alpha: 0.4),
                          child: Row(
                            children: [
                              HeroSprite(
                                heroClass: cls, 
                                width: 80, 
                                height: 80,
                                animate: isSelected,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cls.name.toUpperCase(),
                                      style: TextStyle(
                                        fontFamily: 'Cinzel',
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? const Color(0xFFF5C842) : Colors.white70,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _getClassDesc(cls),
                                      style: const TextStyle(
                                        fontFamily: 'Crimson Text',
                                        fontSize: 14,
                                        color: Color(0xFFC8B89A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.auto_awesome, color: Color(0xFFF5C842), size: 20)
                                    .animate(onPlay: (c) => c.repeat())
                                    .shimmer(),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: (200 + CharacterClass.values.indexOf(cls) * 100).ms);
                  }),

                  const SizedBox(height: 40),

                  // Submit Button
                  if (_isCreating)
                    const CircularProgressIndicator(color: Color(0xFFF5C842))
                  else
                    GestureDetector(
                      onTap: _createCharacter,
                      child: Container(
                        height: 60,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF8B6914), Color(0xFFD4A017)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFD4A017).withValues(alpha: 0.3),
                              blurRadius: 20,
                              spreadRadius: 2,
                            )
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            'START YOUR LEGEND',
                            style: TextStyle(
                              fontFamily: 'Cinzel',
                              color: Color(0xFF1A1208),
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 800.ms).scale(begin: const Offset(0.9, 0.9)),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getClassDesc(CharacterClass cls) {
    switch (cls) {
      case CharacterClass.warrior: return 'Stalwart protector. Gains bonus XP from physical rituals.';
      case CharacterClass.mage: return 'Seeker of wisdom. Extra XP from mental and learning tasks.';
      case CharacterClass.ranger: return 'Master of survival. Rewards for health and wellness habits.';
      case CharacterClass.cleric: return 'Healer of spirit. Bonuses for social and creative rituals.';
    }
  }
}
