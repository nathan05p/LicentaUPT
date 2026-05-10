import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../models/quest.dart';
import '../providers/app_provider.dart';
import '../services/audio_service.dart';
import '../theme/medieval_theme.dart';
import 'quests_screen.dart';
import 'habits_screen.dart';
import 'tavern_screen.dart';
import 'kingdom_screen.dart';
import 'stats_screen.dart';
import 'settings_screen.dart';
import '../widgets/shared/glass_card.dart';
import '../widgets/shared/hero_sprite.dart';
import '../helpers/kingdom_background_helper.dart';

class MainHallScreen extends StatefulWidget {
  const MainHallScreen({super.key});

  @override
  State<MainHallScreen> createState() => _MainHallScreenState();
}

class _MainHallScreenState extends State<MainHallScreen> with SingleTickerProviderStateMixin {
  late AnimationController _loopController;
  bool _imagesPreloaded = false;

  @override
  void initState() {
    super.initState();
    _loopController = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkLevelUp());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_imagesPreloaded) {
      _preloadKingdomImages(context);
      _imagesPreloaded = true;
    }
  }

  Future<void> _preloadKingdomImages(BuildContext context) async {
    final paths = [
      'assets/images/kingdoms/kingdom_hovel.png',
      'assets/images/kingdoms/kingdom_village.png',
      'assets/images/kingdoms/kingdom_town.png',
      'assets/images/kingdoms/kingdom_keep.png',
      'assets/images/kingdoms/kingdom_castle.png',
      'assets/images/kingdoms/kingdom_fortress.png',
      'assets/images/kingdoms/kingdom_empire.png',
    ];
    for (final path in paths) {
      if (context.mounted) {
        await precacheImage(AssetImage(path), context);
      }
    }
  }

  @override
  void dispose() {
    _loopController.dispose();
    super.dispose();
  }

  void _checkLevelUp() {
    final provider = context.read<AppProvider>();
    if (provider.lastLevelUpMessage != null) {
      AudioService.instance.playSound('level_up');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.lastLevelUpMessage!, style: MedievalTheme.bodyMedium),
          backgroundColor: const Color(0xFF1A1535),
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          shape: Border.all(color: const Color(0xFFD4A017), width: 1.5),
        ),
      );
      provider.clearLevelUpMessage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final char = provider.character;
    if (char == null) return const Scaffold(backgroundColor: Color(0xFF0D0A1A));

    final today = DateTime.now();
    final questsToday = provider.quests.where((q) => 
      q.isCompleted && q.completedAt != null &&
      q.completedAt!.year == today.year && q.completedAt!.month == today.month && q.completedAt!.day == today.day
    ).length;
    final habitsToday = provider.habits.where((h) => h.isCompletedToday).length;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0A1A),
      body: Stack(
        children: [
          // 1. Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/main_hall_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // 1.5 Animated Effects Overlay
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _loopController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _LiveEffectsPainter(_loopController.value),
                );
              },
            ),
          ),

          // 2. Main Content Scrollable
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                   _buildTopBar(),
                  const SizedBox(height: 16),
                  _CharacterHeader(character: char),
                  const SizedBox(height: 24),
                  const _PriorityQuestsRow(),
                  const SizedBox(height: 24),
                  _KingdomBannerCard(stage: char.kingdomStage.toUpperCase()),
                  const SizedBox(height: 24),
                  _buildModuleGrid(),
                  const SizedBox(height: 24),
                  _ExtendedChroniclePanel(quests: questsToday, habits: habitsToday, level: char.level),
                  const SizedBox(height: 24),
                  const _DailyMessageCard(),
                ],
              ),
            ),
          ),

          // 3. Bottom Navigation Bar
          const Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: _BottomNavBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          icon: const Icon(Icons.bar_chart, color: Color(0xFFD4A017)),
          onPressed: () {
            AudioService.instance.playSound('page_transition');
            Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsScreen()));
          },
        ),
        IconButton(
          icon: const Icon(Icons.settings, color: Color(0xFF9A8460)),
          onPressed: () {
            AudioService.instance.playSound('page_transition');
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
          },
        ),
      ],
    );
  }

  Widget _buildModuleGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ModuleTile(
                title: 'QUEST BOARD',
                subtitle: 'Tasks & Goals',
                iconAsset: 'assets/images/icons/icon_quests.png',
                tileIndex: 0,
                startColor: const Color(0xDA3D0808),
                endColor: const Color(0xDA1A0A0A),
                borderColor: const Color(0x99B42828),
                subtitleColor: const Color(0xB2FF9696),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuestsScreen())),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _ModuleTile(
                title: 'HABITS',
                subtitle: 'Daily Rituals',
                iconAsset: 'assets/images/icons/icon_habits.png',
                tileIndex: 1,
                startColor: const Color(0xDA0A2E0A),
                endColor: const Color(0xDA051A05),
                borderColor: const Color(0x9928A028),
                subtitleColor: const Color(0xB264C864),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HabitsScreen())),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ModuleTile(
                title: 'TAVERN',
                subtitle: 'Diet & Nutrition',
                iconAsset: 'assets/images/icons/icon_tavern.png',
                tileIndex: 2,
                startColor: const Color(0xDA2E1500),
                endColor: const Color(0xDA1A0C00),
                borderColor: const Color(0x99C87814),
                subtitleColor: const Color(0xB2DC9632),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TavernScreen())),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Consumer<AppProvider>(
                builder: (context, provider, _) {
                  final char = provider.character;
                  final level = char?.level ?? 1;
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            KingdomBackgroundHelper.getImagePath(level),
                            fit: BoxFit.cover,
                            opacity: const AlwaysStoppedAnimation(0.35),
                          ),
                        ),
                      ),
                      _ModuleTile(
                        title: 'KINGDOM',
                        subtitle: 'Your Realm',
                        iconAsset: 'assets/images/icons/icon_kingdom.png',
                        tileIndex: 3,
                        startColor: const Color(0x330A1A3D),
                        endColor: const Color(0x33050D1F),
                        borderColor: const Color(0x992850C8),
                        subtitleColor: const Color(0xB26496DC),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KingdomScreen())),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Animations & Background ────────────────────────────────────────

class _LiveEffectsPainter extends CustomPainter {
  final double animationTime;
  static final List<_DustParticle> _particles = List.generate(40, (i) => _DustParticle());

  _LiveEffectsPainter(this.animationTime);

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Glowing Windows / Torchlight Pulses
    final glowPhase = animationTime * math.pi * 2 * 3; // pulse 3 times per loop
    final glowOpacity = ((math.sin(glowPhase) + 1) / 2) * 0.2 + 0.1; 
    
    final windowPaint = Paint()
      ..shader = ui.Gradient.radial(
        Offset.zero, 80, [const Color(0xFFFF9B00).withValues(alpha: glowOpacity), const Color(0x00FF9B00)]
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);

    // Add glows in lower-left and middle-right to match typical tavern windows in the image
    canvas.save();
    canvas.translate(size.width * 0.2, size.height * 0.55);
    canvas.drawCircle(Offset.zero, 80, windowPaint);
    canvas.restore();

    canvas.save();
    canvas.translate(size.width * 0.8, size.height * 0.6);
    canvas.drawCircle(Offset.zero, 70, windowPaint);
    canvas.restore();
    
    // 2. Rolling Fog / Smoke at the bottom
    final fogPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, size.height),
        Offset(0, size.height * 0.5),
        [const Color(0xAA0D0A1A), const Color(0x000D0A1A)]
      );
      
    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, size.height * 0.8);
    
    final wavePhase = animationTime * math.pi * 2;
    for (double i = 0; i <= size.width; i += 20) {
      final waveObj = math.sin((i / size.width * math.pi * 2) + wavePhase + (i * 0.02)) * 30;
      path.lineTo(i, size.height * 0.8 + waveObj);
    }
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, fogPaint);

    // 3. Floating Dust / Embers
    final particlePaint = Paint();
    for (final p in _particles) {
      final x = (p.x + animationTime * p.speedX) % 1.0;
      // move upwards
      double y = (p.y - animationTime * p.speedY);
      if (y < 0) y += 1.0;
      
      final lifePhase = (animationTime * math.pi * 2 * p.speedY * 5) + p.phase;
      final pOpacity = ((math.sin(lifePhase) + 1) / 2) * 0.8;
      
      particlePaint.color = const Color(0xFFFF9B00).withValues(alpha: pOpacity);
      
      final drift = math.sin(animationTime * math.pi * 2 * 2 + p.phase) * size.width * 0.05;
      
      canvas.drawCircle(
        Offset(x * size.width + drift, y * size.height),
        p.size,
        particlePaint
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LiveEffectsPainter old) => old.animationTime != animationTime;
}

class _DustParticle {
  final double x = math.Random().nextDouble();
  final double y = math.Random().nextDouble();
  // negative speedX moves left, positive right
  final double speedX = (math.Random().nextDouble() - 0.5) * 0.1;
  // positive speedY moves up in our logic
  final double speedY = math.Random().nextDouble() * 0.2 + 0.1;
  final double size = math.Random().nextDouble() * 1.5 + 0.5;
  final double phase = math.Random().nextDouble() * math.pi * 2;
}

// ─── Components ───────────────────────────────────────────────────────

class _CharacterHeader extends StatelessWidget {
  final dynamic character;
  const _CharacterHeader({required this.character});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left - Real PNG Sprite
        HeroSprite(
          heroClass: character.characterClass, 
          width: 120, 
          height: 120,
          animate: true,
        ),
        const SizedBox(width: 12),
        // Center - Name & XP
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                character.name,
                style: const TextStyle(
                  fontFamily: 'Cinzel',
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF5C842),
                  shadows: [
                    Shadow(color: Color(0x66D4A017), blurRadius: 8, offset: Offset(0, 2))
                  ]
                ),
              ),
              const SizedBox(height: 6),
              _XPBar(progress: character.levelProgress),
              const SizedBox(height: 4),
              Text(
                '${character.xp} / ${character.xpForNextLevel} XP',
                style: const TextStyle(
                  fontFamily: 'Crimson Text',
                  fontSize: 11,
                  color: Color(0xFF9A8460),
                ),
              ),
            ],
          ),
        ),
        // Right - Level Badge
        SizedBox(
          width: 60,
          height: 70,
          child: CustomPaint(
            painter: _LevelBadgePainter(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('👑', style: TextStyle(fontSize: 16)),
                const Text('LVL', style: TextStyle(fontFamily: 'Cinzel', fontSize: 9, color: Color(0xFF9A8460))),
                Text(
                  '${character.level}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFF5C842)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _XPBar extends StatelessWidget {
  final double progress;
  const _XPBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 14,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0xFF8B6914), width: 1.5),
      ),
      child: Stack(
        children: [
          // Base Fill
          FractionallySizedBox(
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5.5),
                gradient: const LinearGradient(colors: [Color(0xFFD4A017), Color(0xFFF5C842)]),
              ),
            ),
          ),
          // Animated Sweep Shimmer
          ClipRRect(
            borderRadius: BorderRadius.circular(5.5),
            child: LayoutBuilder(builder: (context, constraints) {
              return Transform.translate(
                offset: const Offset(-20, 0),
                child: Container(
                  width: 30,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [const Color(0x00FFFFFF), Colors.white.withValues(alpha: 0.5), const Color(0x00FFFFFF)],
                    ),
                  ),
                ).animate(onPlay: (c) => c.repeat())
                 .moveX(begin: -30, end: constraints.maxWidth, duration: 2500.ms),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _KingdomBannerCard extends StatelessWidget {
  final String stage;
  const _KingdomBannerCard({required this.stage});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Animate(
          onPlay: (controller) => controller.repeat(reverse: true),
        ).custom(
          duration: 1500.ms,
          builder: (context, value, _) {
            final opacity = (math.sin(value * math.pi) + 1) / 2 * 0.5 + 0.3; // 0.3 to 0.8
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF140F28).withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD4A017).withValues(alpha: opacity), width: 1.5),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Inner Gradient
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF2A1F50).withValues(alpha: 0.4),
                            const Color(0xFF1A1535).withValues(alpha: 0.4),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      SizedBox(
                        width: 180,
                        height: 140,
                        child: CustomPaint(painter: _CastlePainter()),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'YOUR KINGDOM: $stage',
                        style: const TextStyle(fontFamily: 'Cinzel', fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFF5C842), letterSpacing: 1.5),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Expand your realm by completing daily quests\nand forging lasting habits.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'Crimson Text', fontStyle: FontStyle.italic, fontSize: 13, color: Color(0xFF9A8460)),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
        ),
      ),
    );
  }
}

class _ModuleTile extends StatefulWidget {
  final String title;
  final String subtitle;
  final String iconAsset;
  final int tileIndex;
  final Color startColor;
  final Color endColor;
  final Color borderColor;
  final Color subtitleColor;
  final VoidCallback onTap;

  const _ModuleTile({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.tileIndex,
    required this.startColor,
    required this.endColor,
    required this.borderColor,
    required this.subtitleColor,
    required this.onTap,
  });

  @override
  State<_ModuleTile> createState() => _ModuleTileState();
}

class _ModuleTileState extends State<_ModuleTile> with TickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _tapController;
  late Animation<double> _tapScale;
  late AnimationController _breathController;
  late Animation<double> _breathScale;

  @override
  void initState() {
    super.initState();
    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _tapScale = Tween<double>(begin: 1.0, end: 0.88)
      .animate(CurvedAnimation(parent: _tapController, curve: Curves.easeOut));

    final breathDurationMs = 2000 + widget.tileIndex * 300;
    _breathController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: breathDurationMs),
    )..repeat(reverse: true);
    _breathScale = Tween<double>(begin: 1.0, end: 1.06)
      .animate(CurvedAnimation(parent: _breathController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _tapController.dispose();
    _breathController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _tapController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _tapController.reverse();
    setState(() => _isPressed = false);
    AudioService.instance.playSound('page_transition');
    widget.onTap();
  }

  void _handleTapCancel() {
    _tapController.reverse();
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: _tapScale,
        builder: (context, child) => Transform.scale(
          scale: _tapScale.value,
          child: child,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              height: 90,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: widget.borderColor, width: 1.0),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [widget.startColor, widget.endColor],
                ),
              ),
              child: Row(
                children: [
                  // Oscillating breathing animation
                  AnimatedBuilder(
                    animation: _breathScale,
                    builder: (context, child) => Transform.scale(
                      scale: _breathScale.value,
                      child: child,
                    ),
                    child: SizedBox(
                      width: 58,
                      height: 58,
                      child: Image.asset(
                        widget.iconAsset,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.title, style: const TextStyle(fontFamily: 'Cinzel', fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 2),
                        Text(widget.subtitle, style: TextStyle(fontFamily: 'Crimson Text', fontSize: 11, color: widget.subtitleColor)),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExtendedChroniclePanel extends StatelessWidget {
  final int quests;
  final int habits;
  final int level;

  const _ExtendedChroniclePanel({required this.quests, required this.habits, required this.level});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final water = (provider.getTodayWaterTotal() / 1000).toStringAsFixed(1);
    final mood = provider.getTodayMood();
    final sleep = provider.getLastSleep();

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF140F28).withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x66D4A017), width: 1.5),
          ),
          child: Column(
            children: [
              const Text('TODAY\'S CHRONICLE', style: TextStyle(fontFamily: 'Cinzel', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFF5C842), letterSpacing: 2)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ChronicleCol('🗡️', '$quests', 'QUESTS'),
                  _ChronicleCol('🌿', '$habits', 'HABITS'),
                  _ChronicleCol('💧', '$water\L', 'WATER'),
                  _ChronicleCol(mood?.emoji ?? '🌑', mood != null ? 'LOGGED' : 'NONE', 'MOOD'),
                  _ChronicleCol('🛌', sleep != null ? '${sleep.duration.inHours}h' : '---', 'SLEEP'),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyMessageCard extends StatefulWidget {
  const _DailyMessageCard();
  @override
  State<_DailyMessageCard> createState() => _DailyMessageCardState();
}

class _DailyMessageCardState extends State<_DailyMessageCard> {
  int _idx = 0;
  final List<String> _messages = [
    "A journey of a thousand leagues begins with a single step.",
    "The darkest nights produce the brightest stars.",
    "Steel is forged in fire. Character is forged in trial.",
    "A knight's strength is not in his sword, but his heart.",
    "Patience is a bitter plant, but it has sweet fruit.",
  ];

  @override
  void initState() {
    super.initState();
    _idx = DateTime.now().day % _messages.length;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AudioService.instance.playSound('page_transition');
        setState(() => _idx = (_idx + 1) % _messages.length);
      },
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderColor: const Color(0x44D4A017),
        backgroundColor: const Color(0xFFD4A017).withValues(alpha: 0.05),
        child: Row(
          children: [
            const Icon(Icons.menu_book, color: Color(0xFF9A8460), size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                '"${_messages[_idx]}"',
                style: const TextStyle(fontFamily: 'Crimson Text', fontStyle: FontStyle.italic, fontSize: 15, color: Color(0xFFC8B89A)),
              ).animate(key: ValueKey(_idx)).fadeIn(duration: 800.ms),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriorityQuestsRow extends StatelessWidget {
  const _PriorityQuestsRow();

  @override
  Widget build(BuildContext context) {
    var quests = context.watch<AppProvider>().quests
      .where((q) => !q.isCompleted && q.priority.index >= QuestPriority.high.index)
      .toList();
    
    if (quests.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('PRIORITY EDICTS', style: TextStyle(fontFamily: 'Cinzel', fontSize: 14, color: Color(0xFFF5C842), fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        const SizedBox(height: 12),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: quests.length,
            clipBehavior: Clip.none,
            itemBuilder: (context, index) {
              final q = quests[index];
              return Container(
                width: 200,
                margin: const EdgeInsets.only(right: 12),
                child: GlassCard(
                  padding: const EdgeInsets.all(12),
                  borderColor: q.priority.color.withValues(alpha: 0.6),
                  backgroundColor: q.priority.color.withValues(alpha: 0.1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(q.title, style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFE8E0D0)), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, size: 14, color: q.priority.color),
                          const SizedBox(width: 4),
                          Text(q.priority.name.toUpperCase(), style: TextStyle(fontFamily: 'Cinzel', fontSize: 10, color: q.priority.color, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('+${q.xpReward} XP', style: const TextStyle(fontFamily: 'Press Start 2P', fontSize: 8, color: Color(0xFFD4A017))),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ChronicleCol extends StatelessWidget {
  final String icon;
  final String val;
  final String label;
  const _ChronicleCol(this.icon, this.val, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 6),
        Text(val, style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFE8E0D0))),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontFamily: 'Cinzel', fontSize: 9, color: Color(0xFF9A8460))),
      ],
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: const Color(0xFF141223).withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0x668C6914), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavIcon('assets/images/icons/icon_kingdom.png', isActive: true, onTap: () {}),
              _NavIcon('assets/images/icons/icon_quests.png', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuestsScreen()))),
              _NavIcon('📜', useEmoji: true, onTap: () {}), // Notes placeholder
              _NavIcon('assets/images/icons/icon_tavern.png', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TavernScreen()))),
              _NavIcon('assets/images/icons/icon_habits.png', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsScreen()))),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final String iconPath;
  final bool isActive;
  final bool useEmoji;
  final VoidCallback onTap;

  const _NavIcon(this.iconPath, {this.isActive = false, this.useEmoji = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Widget iconWidget;
    if (useEmoji) {
      iconWidget = ColorFiltered(
        colorFilter: isActive
          ? const ColorFilter.mode(Color(0xFFF5C842), BlendMode.modulate)
          : const ColorFilter.mode(Color(0xFF666688), BlendMode.srcATop),
        child: Text(iconPath, style: const TextStyle(fontSize: 22)),
      );
    } else {
      iconWidget = isActive
        ? Image.asset(iconPath, width: 26, height: 26, fit: BoxFit.contain)
        : ColorFiltered(
            colorFilter: const ColorFilter.matrix([
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0,      0,      0,      0.5, 0,
            ]),
            child: Image.asset(iconPath, width: 26, height: 26, fit: BoxFit.contain),
          );
    }
    return GestureDetector(
      onTap: () {
        if (!isActive) {
          AudioService.instance.playSound('page_transition');
          onTap();
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            scale: isActive ? 1.2 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: iconWidget,
          ),
          if (isActive)
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 4, height: 4,
              decoration: const BoxDecoration(color: Color(0xFFD4A017), shape: BoxShape.circle),
            )
          else
            const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _LevelBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.5, 0)
      ..lineTo(size.width, size.height * 0.2)
      ..lineTo(size.width, size.height * 0.8)
      ..lineTo(size.width * 0.5, size.height)
      ..lineTo(0, size.height * 0.8)
      ..lineTo(0, size.height * 0.2)
      ..close();

    // Fill
    canvas.drawPath(path, Paint()..color = const Color(0xFF1A1535));
    // Glow
    canvas.drawPath(path, Paint()
      ..color = const Color(0x66D4A017)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
    );
    // Border
    canvas.drawPath(path, Paint()
      ..color = const Color(0xFFD4A017)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
    );
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _CastlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    const baseColor = Color(0xFFC8B89A);
    const darkColor = Color(0xFFA89880);
    const shadowColor = Color(0xFF8B7355);
    const redFlag = Color(0xFFCC3333);
    const lightColor = Color(0xFFFFCC33);

    final paint = Paint()..style = PaintingStyle.fill;
    void rect(double x, double y, double wd, double ht, Color c) {
      canvas.drawRect(Rect.fromLTWH(x * w, y * h, wd * w, ht * h), paint..color = c);
    }

    // Back wall
    rect(0.2, 0.4, 0.6, 0.4, darkColor);
    
    // Left Tower
    rect(0.1, 0.3, 0.2, 0.6, baseColor);
    rect(0.2, 0.3, 0.1, 0.6, shadowColor); // shading
    // Left roof
    rect(0.08, 0.25, 0.24, 0.05, shadowColor);
    
    // Right Tower
    rect(0.7, 0.3, 0.2, 0.6, shadowColor); // darker since away from light
    rect(0.7, 0.3, 0.1, 0.6, baseColor);
    // Right roof
    rect(0.68, 0.25, 0.24, 0.05, shadowColor);

    // Front Wall
    rect(0.3, 0.5, 0.4, 0.4, baseColor);
    
    // Gate
    canvas.drawArc(Rect.fromLTWH(0.4 * w, 0.6 * h, 0.2 * w, 0.3 * h), math.pi, math.pi, true, paint..color = lightColor);
    rect(0.4, 0.75, 0.2, 0.15, lightColor); // light fill
    
    // Drawbridge
    final bridgePath = Path()
      ..moveTo(0.4 * w, 0.9 * h)
      ..lineTo(0.6 * w, 0.9 * h)
      ..lineTo(0.7 * w, 1.0 * h)
      ..lineTo(0.3 * w, 1.0 * h)
      ..close();
    canvas.drawPath(bridgePath, paint..color = const Color(0xFF5C4033));

    // Center Main Tower
    rect(0.35, 0.1, 0.3, 0.4, baseColor);
    rect(0.5, 0.1, 0.15, 0.4, shadowColor);
    // Center crenellations
    rect(0.35, 0.05, 0.05, 0.05, baseColor);
    rect(0.45, 0.05, 0.05, 0.05, baseColor);
    rect(0.55, 0.05, 0.05, 0.05, shadowColor);
    
    // Center Flag
    canvas.drawLine(Offset(0.5 * w, 0.05 * h), Offset(0.5 * w, -0.15 * h), paint..color = Colors.black..strokeWidth = 2);
    final flagPath = Path()
      ..moveTo(0.5 * w, -0.15 * h)
      ..lineTo(0.65 * w, -0.1 * h)
      ..lineTo(0.5 * w, -0.05 * h)
      ..close();
    canvas.drawPath(flagPath, paint..color = redFlag);

    // Ambient glow under gate
    canvas.drawCircle(Offset(0.5 * w, 0.9 * h), 0.2 * w, paint..color = lightColor.withValues(alpha: 0.3)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15));
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _KnightSpritePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / 24; // Using a 24x24 grid for more detail
    final h = size.height / 24;

    final paint = Paint()..style = PaintingStyle.fill;
    void rect(double x, double y, double wC, double hC, Color c) {
      paint.color = c;
      canvas.drawRect(Rect.fromLTWH(x * w, y * h, wC * w, hC * h), paint);
    }

    // Colors from image
    const redPlume = Color(0xFFB71C1C);
    const redEye = Color(0xFFFF1744);
    const armorSilver = Color(0xFFB0BEC5);
    const armorSilverDark = Color(0xFF546E7A);
    const armorSilverLight = Color(0xFFECEFF1);
    const tabardBlue = Color(0xFF1565C0);
    const white = Colors.white;
    const gold = Color(0xFFFFD54F);
    const brownBelt = Color(0xFF5D4037);
    const blackVisor = Color(0xFF111111);

    // 1. Red Plume (Back)
    rect(10, 0, 4, 2, redPlume);
    rect(8, 1, 6, 2, redPlume);
    rect(6, 2, 6, 3, redPlume);
    rect(5, 4, 3, 2, redPlume);

    // 2. Armor Legs (Greaves/Boots)
    rect(6, 18, 3, 4, armorSilverDark); rect(15, 18, 3, 4, armorSilverDark); // thighs
    rect(5, 21, 4, 3, armorSilver); rect(15, 21, 4, 3, armorSilver); // boots

    // 3. Tabard / Body
    rect(8, 10, 8, 9, tabardBlue); // blue tabard base
    // White Cross on Tabard
    rect(11, 12, 2, 5, white); // vertical bar
    rect(9, 13, 6, 2, white); // horizontal bar

    // 4. Belt
    rect(8, 16, 8, 1.5, brownBelt);
    rect(11, 16, 2, 1.5, gold); // buckle

    // 5. Pauldrons (Shoulders)
    rect(6, 9, 4, 4, armorSilver); // left pauldron
    rect(14, 9, 4, 4, armorSilver); // right pauldron
    rect(6, 9, 4, 1, armorSilverLight); // highlight top

    // 6. Arms (Silver)
    rect(5, 12, 2, 5, armorSilver); // left arm
    rect(17, 12, 2, 5, armorSilver); // right arm

    // 7. Shield (Held in Left Hand - Viewer's Right)
    rect(16, 12, 7, 8, armorSilverLight); // shield border
    rect(17, 13, 5, 6, tabardBlue); // shield face
    // White Cross on Shield
    rect(19, 14, 1, 4, white);
    rect(18, 15, 3, 1, white);

    // 8. Sword (Held in Right Hand - Viewer's Left)
    rect(3, 2, 1.5, 10, armorSilver); // blade
    rect(3, 2, 0.5, 10, armorSilverLight); // blade highlight
    rect(1, 11, 5, 1, gold); // crossguard
    rect(3, 12, 1.5, 2, redPlume); // handle grip
    rect(3, 14, 1.5, 1.5, gold); // pommel

    // 9. Helmet
    rect(9, 4, 7, 7, armorSilver); // helm base
    rect(9, 4, 7, 1, armorSilverLight); // top highlight
    rect(10, 6, 6, 2, blackVisor); // visor slit
    rect(11, 6.5, 1, 1, redEye); // glowing eye
    // Visor Grill
    rect(10, 8, 1, 2, armorSilverDark); rect(12, 8, 1, 2, armorSilverDark); rect(14, 8, 1, 2, armorSilverDark);
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
