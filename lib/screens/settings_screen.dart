import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/app_provider.dart';
import '../services/audio_service.dart';
import '../services/notification_service.dart';
import '../widgets/shared/medieval_background.dart';
import '../widgets/shared/glass_card.dart';
import '../widgets/shared/medieval_app_bar.dart';
import '../widgets/shared/bottom_nav_bar.dart';
import '../widgets/shared/section_header.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifsEnabled = true;
  int _devTapCount = 0;

  @override
  void initState() {
    super.initState();
    _notifsEnabled = NotificationService.instance.isEnabled;
  }

  void _handleDevTap(AppProvider provider) {
    _devTapCount++;
    if (_devTapCount >= 7) {
      provider.toggleDeveloperMode();
      _devTapCount = 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          content: GlassCard(
            borderColor: const Color(0xFFD4A017),
            child: Text(
              provider.isDeveloperMode ? 'DEVELOPER SANCTUM UNLOCKED' : 'DEVELOPER SANCTUM SEALED',
              style: const TextStyle(fontFamily: 'Cinzel', color: Color(0xFFF5C842)),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
  }

  void _toggleNotifs(bool val) async {
    setState(() => _notifsEnabled = val);
    await NotificationService.instance.setEnabled(val);
  }

  Future<void> _resetData(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.transparent,
        contentPadding: EdgeInsets.zero,
        content: GlassCard(
          borderColor: const Color(0xFF8B1A1A),
          backgroundColor: const Color(0xFF140F28).withValues(alpha: 0.95),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('FORSAKE YOUR PAST?', style: TextStyle(fontFamily: 'Cinzel', fontSize: 20, color: Color(0xFFCC3333))),
              const SizedBox(height: 16),
              const Text(
                'This will erase your character, all quests, all habits, and all history. Your kingdom will fall to dust.\n\nAre you certain?',
                style: TextStyle(fontFamily: 'Crimson Text', fontSize: 16, color: Color(0xFFE8E0D0)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('NEVERMIND', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFF9A8460))),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B1A1A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('ERASE EVERYTHING', style: TextStyle(fontFamily: 'Cinzel')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm == true && context.mounted) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (context.mounted) {
        await Provider.of<AppProvider>(context, listen: false).init();
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      }
    }
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.transparent,
        contentPadding: EdgeInsets.zero,
        content: GlassCard(
          borderColor: const Color(0xFFD4A017),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('📜', style: TextStyle(fontSize: 28)),
                  SizedBox(width: 12),
                  Text('ABOUT THIS TOME', style: TextStyle(fontFamily: 'Cinzel', fontSize: 18, color: Color(0xFFF5C842))),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Medieval Life OS', style: TextStyle(fontFamily: 'Cinzel', fontSize: 16, color: Color(0xFFD4A017))),
              const SizedBox(height: 12),
              const Text(
                'A mystical ledger crafted to guide wayward souls toward discipline and glory. May your quests be fruitful and your habits unbroken.',
                style: TextStyle(fontFamily: 'Crimson Text', fontStyle: FontStyle.italic, fontSize: 15, color: Color(0xFFC8B89A)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              const Text('Version 1.0.0', style: TextStyle(fontFamily: 'Cinzel', fontSize: 10, color: Color(0xFF9A8460))),
              const Text('Forged by a humble code-smith.', style: TextStyle(fontFamily: 'Crimson Text', fontSize: 11, color: Color(0xFF9A8460))),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4A017).withValues(alpha: 0.2),
                    side: const BorderSide(color: Color(0xFFD4A017)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Return', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFFF5C842))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: const MedievalAppBar(title: '⚙️ KINGDOM ARCHIVES'),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.only(bottom: 24.0, left: 16, right: 16),
        child: BottomNavBar(activeIndex: 4),
      ),
      body: Stack(
        children: [
          const MedievalBackground(),

          SafeArea(
            bottom: false,
            child: Consumer<AppProvider>(
              builder: (context, provider, _) {
                return ListView(
                  padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 120),
                  children: [
                    if (provider.isDeveloperMode) ...[
                      const SectionHeader(title: 'DEVELOPER SANCTUM', titleColor: Color(0xFFD4A017), accentColor: Color(0xFFF5C842)),
                      const SizedBox(height: 12),
                      GlassCard(
                        borderColor: const Color(0xFFF5C842),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => provider.devAwardXp(500),
                              icon: const Icon(Icons.bolt, color: Colors.black),
                              label: const Text('INJECT +500 XP'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF5C842),
                                foregroundColor: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'LEVEL: ${provider.character?.level} | XP: ${provider.character?.xp}',
                              style: const TextStyle(fontFamily: 'Press Start 2P', fontSize: 10, color: Color(0xFFF5C842)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],

                    const SectionHeader(title: 'SENSES & ALERTS').animate().fadeIn(duration: 400.ms),
                    const SizedBox(height: 12),
                    
                    GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          _SettingsTile(
                            icon: '🎵',
                            title: 'Minstrel Sounds',
                            subtitle: 'Fanfares and chimes of victory',
                            trailing: Switch(
                              value: provider.soundEnabled,
                              onChanged: (val) => provider.toggleSound(),
                              activeColor: const Color(0xFF1A1208),
                              activeTrackColor: const Color(0xFFF5C842),
                              inactiveThumbColor: const Color(0xFF9A8460),
                              inactiveTrackColor: const Color(0xFF140F28),
                            ),
                          ),
                          Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 16), color: const Color(0x33D4A017)),
                          _SettingsTile(
                            icon: '🦅',
                            title: 'Courier Ravens',
                            subtitle: 'Daily reminders for quests and rituals',
                            trailing: Switch(
                              value: _notifsEnabled,
                              onChanged: _toggleNotifs,
                              activeColor: const Color(0xFF1A1208),
                              activeTrackColor: const Color(0xFFF5C842),
                              inactiveThumbColor: const Color(0xFF9A8460),
                              inactiveTrackColor: const Color(0xFF140F28),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 100.ms).slideX(begin: 0.05),

                    const SizedBox(height: 32),

                    const SectionHeader(title: 'SYSTEM MECHANICS').animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: 12),
                    
                    GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: _SettingsTile(
                        icon: '📜',
                        title: 'About this Tome',
                        subtitle: 'Read the legends of its forging',
                        trailing: const Icon(Icons.chevron_right, color: Color(0xFFD4A017)),
                        onTap: () => _showAbout(context),
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.05),

                    const SizedBox(height: 48),

                    GestureDetector(
                      onTap: () => _resetData(context),
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCC3333).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFCC3333), width: 1.5),
                        ),
                        child: const Center(
                          child: Text(
                            'ABANDON KINGDOM',
                            style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFFCC3333), fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 2),
                          ),
                        ),
                      ).animate().fadeIn(delay: 500.ms),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'This action cannot be undone. Use with extreme caution.',
                      style: TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFCC3333), fontSize: 12),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 600.ms),

                    const SizedBox(height: 48),
                    
                    GestureDetector(
                      onTap: () => _handleDevTap(provider),
                      child: Column(
                        children: [
                          const Text(
                            'A MEDIEVAL LIFE OS',
                            style: TextStyle(fontFamily: 'Cinzel', color: Color(0x66D4A017), fontSize: 14, letterSpacing: 4),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'v1.0.0 — The First Age',
                            style: TextStyle(fontFamily: 'Press Start 2P', color: Color(0x44D4A017), fontSize: 8),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 800.ms),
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

class _SettingsTile extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF140F28).withValues(alpha: 0.5),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x33D4A017)),
              ),
              child: Center(child: Text(icon, style: const TextStyle(fontSize: 18))),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 16, color: Color(0xFFE8E0D0))),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontFamily: 'Crimson Text', fontStyle: FontStyle.italic, fontSize: 13, color: Color(0xFF9A8460))),
                ],
              ),
            ),
            const SizedBox(width: 12),
            trailing,
          ],
        ),
      ),
    );
  }
}
