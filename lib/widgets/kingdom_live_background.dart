import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../helpers/kingdom_background_helper.dart';

class KingdomLiveBackground extends StatefulWidget {
  final int level;
  const KingdomLiveBackground({required this.level, super.key});

  @override
  State<KingdomLiveBackground> createState() => _KingdomLiveBackgroundState();
}

class _KingdomLiveBackgroundState extends State<KingdomLiveBackground> with TickerProviderStateMixin {
  late AnimationController _starsController;
  late AnimationController _particlesController;

  @override
  void initState() {
    super.initState();
    _starsController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _particlesController = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  }

  @override
  void dispose() {
    _starsController.dispose();
    _particlesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = KingdomBackgroundHelper.getImagePath(widget.level);

    return Stack(
      children: [
        // LAYER 1 — Animated background image
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 1200),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.97, end: 1.0).animate(animation),
                  child: child,
                ),
              );
            },
            child: Image.asset(
              imagePath,
              key: ValueKey(imagePath),
              fit: BoxFit.cover,
            ),
          ),
        ),

        // LAYER 2 — Dark overlay gradient
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.1),
                  Colors.black.withOpacity(0.55),
                  Colors.black.withOpacity(0.85),
                ],
                stops: const [0.0, 0.4, 0.7, 1.0],
              ),
            ),
          ),
        ),

        // LAYER 3 — Star twinkle overlay
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _starsController,
            builder: (context, _) => CustomPaint(
              painter: _StarSkyPainter(_starsController.value),
            ),
          ),
        ),

        // LAYER 4 — Ambient particle layer
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _particlesController,
            builder: (context, _) => CustomPaint(
              painter: _AmbientParticlesPainter(_particlesController.value, widget.level),
            ),
          ),
        ),
      ],
    );
  }
}

class _StarSkyPainter extends CustomPainter {
  final double animationTime;
  static final List<_SkyStar> _stars = List.generate(18, (i) => _SkyStar());

  _StarSkyPainter(this.animationTime);

  @override
  void paint(Canvas canvas, Size size) {
    final starPaint = Paint()..color = Colors.white;

    for (final star in _stars) {
      final phase = (animationTime * math.pi * 2 * star.speed) + star.phase;
      final opacity = ((math.sin(phase) + 1) / 2) * 0.8 + 0.2;
      
      starPaint.color = Colors.white.withOpacity(opacity);
      
      final cx = size.width * star.x;
      final cy = size.height * 0.4 * star.y; // top 40% of screen

      // Draw cross shape star
      canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy), width: star.size, height: star.size * 3), starPaint);
      canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy), width: star.size * 3, height: star.size), starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarSkyPainter old) => old.animationTime != animationTime;
}

class _SkyStar {
  final double x = math.Random().nextDouble();
  final double y = math.Random().nextDouble();
  final double speed = math.Random().nextDouble() * 1.5 + 0.5;
  final double phase = math.Random().nextDouble() * math.pi * 2;
  final double size = math.Random().nextDouble() * 1.0 + 0.5;
}

class _AmbientParticlesPainter extends CustomPainter {
  final double animationTime;
  final int level;
  static final List<_AmbientParticle> _particles = List.generate(30, (i) => _AmbientParticle());

  _AmbientParticlesPainter(this.animationTime, this.level);

  @override
  void paint(Canvas canvas, Size size) {
    if (level <= 9) {
      // Smoke particles for Hovel / Village
      final smokePaint = Paint()
        ..color = Colors.white.withOpacity(0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

      for (int i = 0; i < 10; i++) {
        final p = _particles[i];
        final dy = (p.y - animationTime * p.speedY) % 1.0;
        final dx = p.x + math.sin(animationTime * math.pi * 2 + p.phase) * 0.05;
        
        final finalY = dy < 0 ? 1.0 + dy : dy;

        canvas.drawCircle(
          Offset(size.width * 0.5 + dx * 100, size.height * 0.5 * finalY + size.height * 0.2),
          p.size * 4,
          smokePaint,
        );
      }
    } else if (level >= 15) {
      // Torch / Gate Glows for Keep+
      final glowPhase = animationTime * math.pi * 2 * 4;
      final glowOpacity = ((math.sin(glowPhase) + 1) / 2) * 0.3 + 0.2; 
      
      final glowPaint = Paint()
        ..shader = ui.Gradient.radial(Offset.zero, 60, [const Color(0xFFFF9B00).withValues(alpha: glowOpacity), const Color(0x00FF9B00)])
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

      canvas.save();
      canvas.translate(size.width * 0.3, size.height * 0.65);
      canvas.drawCircle(Offset.zero, 60, glowPaint);
      canvas.restore();
      
      canvas.save();
      canvas.translate(size.width * 0.7, size.height * 0.65);
      canvas.drawCircle(Offset.zero, 60, glowPaint);
      canvas.restore();
    }

    // Firefly particles lower half for all stages
    final fireflyPaint = Paint();
    for (int i = 10; i < 30; i++) {
        final p = _particles[i];
        final tPhase = animationTime * math.pi * 2;
        
        // Loop upwards slowly
        double py = p.y - (animationTime * p.speedY * 0.5);
        if (py < 0) py += 1.0;

        // Wavy X offset
        double px = p.x + math.sin(tPhase + p.phase) * 0.05;

        final opacity = ((math.sin(tPhase * 2 + p.phase) + 1) / 2) * 0.8 + 0.2;
        fireflyPaint.color = const Color(0xFFD4A017).withOpacity(opacity);
        
        canvas.drawCircle(Offset(px * size.width, size.height * 0.5 + py * size.height * 0.5), p.size * 1.5, fireflyPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientParticlesPainter old) => old.animationTime != animationTime || old.level != level;
}

class _AmbientParticle {
  final double x = math.Random().nextDouble();
  final double y = math.Random().nextDouble();
  final double speedY = math.Random().nextDouble() * 0.5 + 0.2;
  final double size = math.Random().nextDouble() * 1.5 + 0.5;
  final double phase = math.Random().nextDouble() * math.pi * 2;
}
