import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';

class MedievalBackground extends StatefulWidget {
  final bool warmLanterns;
  final String imagePath;
  final double opacity;
  final double blur;

  const MedievalBackground({
    super.key, 
    this.warmLanterns = false,
    this.imagePath = 'assets/images/main_hall_bg.jpg',
    this.opacity = 0.65,
    this.blur = 0.0,
  });

  @override
  State<MedievalBackground> createState() => _MedievalBackgroundState();
}

class _MedievalBackgroundState extends State<MedievalBackground> with SingleTickerProviderStateMixin {
  late AnimationController _loopController;

  @override
  void initState() {
    super.initState();
    _loopController = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
  }

  @override
  void dispose() {
    _loopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        children: [
          // 1. Base Image
          Positioned.fill(
            child: Image.asset(
              widget.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(color: Colors.black),
            ),
          ),
          
          // 2. Blur layer if needed
          if (widget.blur > 0)
            Positioned.fill(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: widget.blur, sigmaY: widget.blur),
                child: Container(color: Colors.transparent),
              ),
            ),

          // 3. Dark Overlay for UI legibility
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: widget.opacity),
            ),
          ),

          // 4. Animated "Living" Effects (Stars & Lanterns)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _loopController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _BackgroundPainter(_loopController.value, widget.warmLanterns),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  final double animationTime;
  final bool warmLanterns;
  static final List<_Star> _stars = List.generate(30, (i) => _Star());

  _BackgroundPainter(this.animationTime, this.warmLanterns);

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Stars twinkle in the upper sky
    final starPaint = Paint()..color = Colors.white;
    for (final star in _stars) {
      final phase = (animationTime * math.pi * 2 * star.speed) + star.phase;
      final opacity = ((math.sin(phase) + 1) / 2) * 0.8 + 0.2; 
      starPaint.color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(Offset(size.width * star.x, size.height * 0.4 * star.y), star.size, starPaint);
    }

    // 2. Optional warm hearth glow for specific areas
    if (warmLanterns) {
      final warmGlow = Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, size.height),
          Offset(0, size.height * 0.7),
          [const Color(0x44FF6B2B), const Color(0x00FF6B2B)],
        );
      canvas.drawRect(Rect.fromLTWH(0, size.height * 0.7, size.width, size.height * 0.3), warmGlow);
    }

    // 3. Floating Lantern/Torch Pulse effect
    final lanternPhase = animationTime * math.pi * 2 * 6;
    final glowOpacity = ((math.sin(lanternPhase) + 1) / 2) * 0.3 + 0.3;
    
    _drawLantern(canvas, Offset(size.width * 0.15, size.height * 0.65), glowOpacity);
    _drawLantern(canvas, Offset(size.width * 0.85, size.height * 0.68), glowOpacity);
  }

  void _drawLantern(Canvas canvas, Offset pos, double glowOpacity) {
    final glowColor = warmLanterns ? const Color(0xFFFF6B2B) : const Color(0xFFFF8C00);

    final glowPaint = Paint()
      ..shader = ui.Gradient.radial(
        pos,
        50,
        [glowColor.withValues(alpha: glowOpacity), glowColor.withValues(alpha: 0.0)],
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(pos, 50, glowPaint);

    final bodyPaint = Paint()..color = const Color(0xFF221A10);
    canvas.drawRect(Rect.fromCenter(center: pos, width: 12, height: 18), bodyPaint);
    final lightPaint = Paint()..color = const Color(0xFFFFE0A0);
    canvas.drawRect(Rect.fromCenter(center: pos, width: 8, height: 12), lightPaint);
    final path = Path()
      ..moveTo(pos.dx - 8, pos.dy - 9)
      ..lineTo(pos.dx, pos.dy - 16)
      ..lineTo(pos.dx + 8, pos.dy - 9)
      ..close();
    canvas.drawPath(path, bodyPaint);
  }

  @override
  bool shouldRepaint(covariant _BackgroundPainter old) => old.animationTime != animationTime || old.warmLanterns != warmLanterns;
}

class _Star {
  final double x = math.Random().nextDouble();
  final double y = math.Random().nextDouble();
  final double speed = math.Random().nextDouble() * 2 + 3;
  final double phase = math.Random().nextDouble() * math.pi * 2;
  final double size = math.Random().nextDouble() * 1.5 + 0.5;
}
