import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/character.dart';
import '../providers/app_provider.dart';
import '../theme/medieval_theme.dart';
import '../widgets/shared/glass_card.dart';
import '../helpers/kingdom_background_helper.dart';
import '../widgets/kingdom_live_background.dart';

// ─── Kingdom Screen ───────────────────────────────────────────────────────────
class KingdomScreen extends StatefulWidget {
  const KingdomScreen({super.key});

  @override
  State<KingdomScreen> createState() => _KingdomScreenState();
}

class _KingdomScreenState extends State<KingdomScreen> {
  int? _previousLevel;

  @override
  void initState() {
    super.initState();
    // Capture initial level to detect transitions later
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<AppProvider>();
      if (provider.character != null) {
        setState(() {
          _previousLevel = provider.character!.level;
        });
      }
    });
  }

  void _checkStageTransition(int currentLevel) {
    if (_previousLevel == null) {
      _previousLevel = currentLevel;
      return;
    }

    if (currentLevel > _previousLevel!) {
      final prevStage = KingdomBackgroundHelper.getStageName(_previousLevel!);
      final currStage = KingdomBackgroundHelper.getStageName(currentLevel);

      if (prevStage != currStage) {
        _showStageTransitionOverlay(currStage);
      }
      _previousLevel = currentLevel;
    }
  }

  void _showStageTransitionOverlay(String newStageName) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black87,
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, anim1, anim2) {
        Future.delayed(const Duration(milliseconds: 2500), () {
          if (context.mounted) Navigator.of(context).pop();
        });

        return Material(
          color: Colors.transparent,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'YOUR KINGDOM HAS GROWN',
                  style: MedievalTheme.label.copyWith(
                    color: MedievalTheme.parchmentDim,
                    letterSpacing: 2,
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.5, end: 0),
                const SizedBox(height: 16),
                Text(
                  newStageName.toUpperCase(),
                  style: MedievalTheme.titleLarge.copyWith(
                    color: MedievalTheme.gold,
                    fontSize: 48,
                    shadows: [
                      const Shadow(
                        color: MedievalTheme.gold,
                        blurRadius: 20,
                      )
                    ],
                  ),
                ).animate()
                 .fadeIn(delay: 200.ms, duration: 600.ms)
                 .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), curve: Curves.easeOutBack),
                 // Added particle burst effect visually with animate
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final char = provider.character;
    if (char == null) return const Scaffold(backgroundColor: Color(0xFF0D0A1A));

    // Check transition on rebuild
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkStageTransition(char.level);
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0D0A1A),
      body: Stack(
        children: [
          // 1. BACKGROUND — fills entire screen
          Positioned.fill(
            child: KingdomLiveBackground(
              level: char.level,
            ),
          ),

          // 2. CONTENT — scrollable on top
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _buildInfoPanel(char).animate().slideY(
                        begin: 1.0, 
                        end: 0, 
                        duration: 600.ms, 
                        curve: Curves.easeOutCubic
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      color: Colors.transparent,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Text(
            '🏰 YOUR KINGDOM',
            style: MedievalTheme.titleMedium.copyWith(
              color: MedievalTheme.gold,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoPanel(Character character) {
    final level = character.level;
    final stageName = KingdomBackgroundHelper.getStageName(level);
    final progress = KingdomBackgroundHelper.getStageProgress(level);
    final levelsToGo = KingdomBackgroundHelper.levelsToNextStage(level);
    final nextStageName = KingdomBackgroundHelper.getNextStageName(level);
    final nextDesc = KingdomBackgroundHelper.getNextStageDescription(level);

    final isMax = levelsToGo == 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ROW 1 — Stage name + Level badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR REALM',
                      style: MedievalTheme.label.copyWith(
                        color: const Color(0xFF9A8460),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stageName,
                      style: MedievalTheme.titleLarge.copyWith(
                        color: const Color(0xFFD4A017),
                        fontSize: 42,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
                _LevelBadge(level: level),
              ],
            ),
            const SizedBox(height: 24),

            // ROW 2 — Stage progress bar
            if (!isMax) ...[
              Stack(
                children: [
                  Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A0812),
                      border: Border.all(color: const Color(0xFF3D2E15), width: 1.5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B6914), Color(0xFFD4A017)],
                        ),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFD4A017).withValues(alpha: 0.4),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .shimmer(duration: 2000.ms, color: Colors.white24),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$levelsToGo LEVELS TO GO',
                    style: MedievalTheme.label.copyWith(
                      color: MedievalTheme.parchmentDim,
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    nextStageName.toUpperCase(),
                    style: MedievalTheme.label.copyWith(
                      color: MedievalTheme.gold,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],

            // ROW 3 — Next unlock description
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2D2311)),
              ),
              child: Row(
                children: [
                  Icon(
                    isMax ? Icons.auto_awesome : Icons.lock, 
                    color: MedievalTheme.gold, 
                    size: 20
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      nextDesc,
                      style: MedievalTheme.bodyMedium.copyWith(
                        color: isMax ? MedievalTheme.gold : MedievalTheme.parchment,
                        fontStyle: FontStyle.italic,
                        fontSize: 14,
                        fontFamily: 'CrimsonText',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  final int level;
  const _LevelBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70,
      height: 75,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4A017).withValues(alpha: 0.3),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: CustomPaint(
        painter: _ShieldPainter(),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'LVL',
                style: MedievalTheme.label.copyWith(
                  color: const Color(0xFF8B6914),
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                level.toString(),
                style: const TextStyle(
                  fontFamily: 'PressStart2P',
                  color: Color(0xFFF5C842),
                  fontSize: 24,
                  shadows: [
                    Shadow(color: Color(0xFF8B6914), offset: Offset(1, 1), blurRadius: 2)
                  ],
                ),
              ),
              const SizedBox(height: 8), // Push up slightly for shield point
            ],
          ),
        ),
      ),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Shield path
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.6)
      ..quadraticBezierTo(size.width / 2, size.height * 1.05, 0, size.height * 0.6)
      ..close();

    // Fill
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2C2415), Color(0xFF141009)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, fillPaint);

    // Border
    final borderPaint = Paint()
      ..color = const Color(0xFF9A8460)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, borderPaint);
    
    // Inner border
    final innerPath = Path()
      ..moveTo(3, 3)
      ..lineTo(size.width - 3, 3)
      ..lineTo(size.width - 3, size.height * 0.58)
      ..quadraticBezierTo(size.width / 2, size.height * 0.98, 3, size.height * 0.58)
      ..close();
    final innerBorder = Paint()
      ..color = const Color(0xFFD4A017).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(innerPath, innerBorder);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
