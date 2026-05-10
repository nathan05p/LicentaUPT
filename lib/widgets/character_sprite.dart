import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/medieval_theme.dart';
import '../models/character.dart';

// ─── Tier helper ──────────────────────────────────────────────────────────────
/// Returns 0-3 based on level milestone: 0=lv1-4, 1=lv5-9, 2=lv10-19, 3=lv20+
int _spriteTier(int level) {
  if (level < 5) return 0;
  if (level < 10) return 1;
  if (level < 20) return 2;
  return 3;
}

// ─── CharacterSprite widget ────────────────────────────────────────────────────
/// A 48×48 pixel-art sprite for a [CharacterClass] that animates:
///   • Idle "breathing" (gentle vertical bob)
///   • Level-up flash (golden glow pulse, call [triggerLevelUp])
class CharacterSprite extends StatefulWidget {
  final CharacterClass characterClass;
  final int level;
  final double size;

  const CharacterSprite({
    super.key,
    required this.characterClass,
    required this.level,
    this.size = 96,
  });

  // Allow external trigger via GlobalKey<CharacterSpriteState>
  @override
  State<CharacterSprite> createState() => CharacterSpriteState();
}

class CharacterSpriteState extends State<CharacterSprite>
    with TickerProviderStateMixin {
  late AnimationController _breathController;
  late AnimationController _levelUpController;

  late Animation<double> _breathAnim;
  late Animation<double> _levelUpAnim;

  @override
  void initState() {
    super.initState();

    // Subtle breathing oscillation (1.6 second period)
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _breathAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );

    // Level-up gold pulse (0.8 s, runs once when triggered)
    _levelUpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _levelUpAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _levelUpController, curve: Curves.easeOut),
    );
  }

  /// Call this to play the golden level-up flash animation.
  void triggerLevelUp() {
    _levelUpController.forward(from: 0);
  }

  @override
  void dispose() {
    _breathController.dispose();
    _levelUpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_breathAnim, _levelUpAnim]),
      builder: (context, _) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _SpritePainter(
              characterClass: widget.characterClass,
              tier: _spriteTier(widget.level),
              breathT: _breathAnim.value,
              levelUpT: _levelUpAnim.value,
              pixelSize: widget.size / 16, // we define sprites on a 16×16 grid
            ),
          ),
        );
      },
    );
  }
}

// ─── Pixel coordinate helpers ─────────────────────────────────────────────────
/// A pixel is a filled square at (col, row) in the 16×16 sprite grid.
void _px(Canvas canvas, double px, int col, int row, Color color,
    {double offsetY = 0}) {
  final rect = Rect.fromLTWH(
    col * px,
    row * px + offsetY,
    px,
    px,
  );
  canvas.drawRect(rect, Paint()..color = color);
}

/// Fill a rectangular block of pixels.
void _block(Canvas canvas, double px, int col, int row, int w, int h,
    Color color, {double offsetY = 0}) {
  for (int r = row; r < row + h; r++) {
    for (int c = col; c < col + w; c++) {
      _px(canvas, px, c, r, color, offsetY: offsetY);
    }
  }
}

// ─── Colour palette shortcuts ─────────────────────────────────────────────────
const _skin   = Color(0xFFD4956A); // warm skin tone
const _skinSh = Color(0xFFB07040); // skin shadow
const _hair   = Color(0xFF3A1F00); // dark brown hair
const _eye    = Color(0xFF0A0A0A); // eye dot
const _white  = Color(0xFFEEEEEE);

// Warrior palette
const _warIron  = Color(0xFF7A8A9A); // iron armour
const _warIronD = Color(0xFF4A5A6A); // dark iron
const _warRed   = Color(0xFF8B1A1A); // tabard red

// Mage palette
const _mageRobe = Color(0xFF3D1A5C); // dark purple robe
const _mageAcc  = Color(0xFF9B59B6); // purple accent
const _mageGlow = Color(0xFF5B9BD5); // orb glow blue

// Ranger palette
const _rngGreen = Color(0xFF2A5C2A); // forest green
const _rngLeather = Color(0xFF6B4A2A); // leather brown
const _rngQuiv  = Color(0xFF8B6914); // quiver gold

// Cleric palette
const _clrRobe  = Color(0xFFE8D5A3); // pale robe
const _clrGold  = Color(0xFFD4A017); // holy gold
const _clrBlue  = Color(0xFF1A3A5C); // mantle blue

// ─── CustomPainter ────────────────────────────────────────────────────────────
class _SpritePainter extends CustomPainter {
  final CharacterClass characterClass;
  final int tier;       // 0-3
  final double breathT; // 0..1 oscillates
  final double levelUpT;// 0..1 one-shot
  final double pixelSize;

  const _SpritePainter({
    required this.characterClass,
    required this.tier,
    required this.breathT,
    required this.levelUpT,
    required this.pixelSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final px = pixelSize;
    // Breathing: body bobs 0..1 pixel (sub-pixel via fractional offset)
    final dy = math.sin(breathT * math.pi) * px * 0.5;

    // Draw the appropriate class sprite
    switch (characterClass) {
      case CharacterClass.warrior:
        _drawWarrior(canvas, px, tier, dy);
        break;
      case CharacterClass.mage:
        _drawMage(canvas, px, tier, dy);
        break;
      case CharacterClass.ranger:
        _drawRanger(canvas, px, tier, dy);
        break;
      case CharacterClass.cleric:
        _drawCleric(canvas, px, tier, dy);
        break;
    }

    // Level-up glow overlay
    if (levelUpT > 0) {
      final glowOpacity = math.sin(levelUpT * math.pi);
      final glowPaint = Paint()
        ..color = MedievalTheme.goldLight.withValues(alpha: glowOpacity * 0.55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, px * 3 * levelUpT);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(px),
        ),
        glowPaint,
      );

      // Sparkle particles
      final rand = math.Random(42); // fixed seed for deterministic positions
      for (int i = 0; i < 8; i++) {
        final sparklePaint = Paint()
          ..color = MedievalTheme.goldLight
              .withValues(alpha: glowOpacity * rand.nextDouble());
        final sx = rand.nextDouble() * size.width;
        final sy = rand.nextDouble() * size.height;
        final sr = px * 0.5 * glowOpacity;
        canvas.drawRect(Rect.fromCenter(center: Offset(sx, sy), width: sr, height: sr), sparklePaint);
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // WARRIOR
  // ═══════════════════════════════════════════════════════════════════════
  void _drawWarrior(Canvas canvas, double px, int tier, double dy) {
    // ── HEAD (all tiers share base face) ──
    _block(canvas, px, 6, 1, 4, 1, _hair, offsetY: dy);   // hair top
    _block(canvas, px, 5, 2, 6, 1, _hair, offsetY: dy);   // hair sides
    _block(canvas, px, 5, 3, 6, 3, _skin, offsetY: dy);   // face
    _px(canvas, px, 6, 4, _eye, offsetY: dy);              // left eye
    _px(canvas, px, 9, 4, _eye, offsetY: dy);              // right eye
    _block(canvas, px, 6, 5, 4, 1, _skinSh, offsetY: dy); // chin shadow

    // ── NECK ──
    _block(canvas, px, 7, 6, 2, 1, _skin, offsetY: dy);

    // ── HELM / HEAD PIECE by tier ──
    if (tier == 0) {
      // Tier 0: simple leather cap
      _block(canvas, px, 5, 2, 6, 1, _rngLeather, offsetY: dy);
      _block(canvas, px, 6, 1, 4, 1, _rngLeather, offsetY: dy);
    } else if (tier == 1) {
      // Tier 1: iron helm (covers top)
      _block(canvas, px, 5, 1, 6, 2, _warIron, offsetY: dy);
      _block(canvas, px, 5, 3, 1, 2, _warIron, offsetY: dy); // left cheek guard
      _block(canvas, px, 10, 3, 1, 2, _warIron, offsetY: dy); // right cheek guard
    } else if (tier == 2) {
      // Tier 2: full winged helm
      _block(canvas, px, 5, 1, 6, 2, _warIronD, offsetY: dy);
      _px(canvas, px, 4, 2, _warIron, offsetY: dy); // left wing
      _px(canvas, px, 11, 2, _warIron, offsetY: dy); // right wing
      _block(canvas, px, 5, 3, 1, 2, _warIronD, offsetY: dy);
      _block(canvas, px, 10, 3, 1, 2, _warIronD, offsetY: dy);
    } else {
      // Tier 3: golden crown helm
      _block(canvas, px, 5, 1, 6, 2, _warIronD, offsetY: dy);
      _px(canvas, px, 6, 0, MedievalTheme.gold, offsetY: dy); // crown spike L
      _px(canvas, px, 8, 0, MedievalTheme.goldLight, offsetY: dy); // crown spike M
      _px(canvas, px, 10, 0, MedievalTheme.gold, offsetY: dy); // crown spike R
      _block(canvas, px, 5, 3, 1, 2, _warIronD, offsetY: dy);
      _block(canvas, px, 10, 3, 1, 2, _warIronD, offsetY: dy);
    }

    // ── BODY / ARMOUR ──
    if (tier == 0) {
      // Simple leather vest
      _block(canvas, px, 5, 7, 6, 5, _rngLeather, offsetY: dy);
      _block(canvas, px, 6, 7, 4, 2, _warRed, offsetY: dy); // tabard stripe
    } else if (tier == 1) {
      // Chain shirt + tabard
      _block(canvas, px, 4, 7, 8, 5, _warIron, offsetY: dy);
      _block(canvas, px, 6, 7, 4, 2, _warRed, offsetY: dy);
      _block(canvas, px, 4, 7, 1, 5, _warIronD, offsetY: dy); // shoulder L
      _block(canvas, px, 11, 7, 1, 5, _warIronD, offsetY: dy); // shoulder R
    } else if (tier == 2) {
      // Plate armour
      _block(canvas, px, 4, 7, 8, 5, _warIronD, offsetY: dy);
      _block(canvas, px, 6, 7, 4, 3, _warRed, offsetY: dy);
      _block(canvas, px, 3, 7, 2, 4, _warIron, offsetY: dy); // pauldron L
      _block(canvas, px, 11, 7, 2, 4, _warIron, offsetY: dy); // pauldron R
      _block(canvas, px, 6, 9, 4, 1, _warIron, offsetY: dy); // breastplate line
    } else {
      // Epic plate + gold trim
      _block(canvas, px, 4, 7, 8, 5, _warIronD, offsetY: dy);
      _block(canvas, px, 6, 7, 4, 3, _warRed, offsetY: dy);
      _block(canvas, px, 3, 7, 2, 4, _warIron, offsetY: dy);
      _block(canvas, px, 11, 7, 2, 4, _warIron, offsetY: dy);
      // Gold trim lines
      _block(canvas, px, 4, 7, 8, 1, MedievalTheme.gold, offsetY: dy);
      _block(canvas, px, 4, 11, 8, 1, MedievalTheme.gold, offsetY: dy);
      _px(canvas, px, 8, 9, MedievalTheme.goldLight, offsetY: dy); // crest jewel
    }

    // ── LEGS ──
    final legColor = tier < 2 ? _rngLeather : _warIronD;
    _block(canvas, px, 5, 12, 2, 3, legColor, offsetY: dy); // left leg
    _block(canvas, px, 9, 12, 2, 3, legColor, offsetY: dy); // right leg
    _block(canvas, px, 5, 14, 2, 1, _warIronD.withValues(alpha: 0.8), offsetY: dy); // boot L
    _block(canvas, px, 9, 14, 2, 1, _warIronD.withValues(alpha: 0.8), offsetY: dy); // boot R

    // ── SWORD (right side) ──
    final swordColor = tier < 2 ? _warIron : MedievalTheme.goldLight;
    _block(canvas, px, 12, 7, 1, 6, swordColor, offsetY: dy); // blade
    _block(canvas, px, 11, 8, 3, 1, _warIronD, offsetY: dy);  // crossguard
    _px(canvas, px, 12, 14, MedievalTheme.gold, offsetY: dy); // pommel

    // ── SHIELD (left side) ──
    _block(canvas, px, 2, 8, 2, 4, tier < 3 ? _warIron : MedievalTheme.gold, offsetY: dy);
    _px(canvas, px, 2, 9, _warRed, offsetY: dy); // shield boss
  }

  // ═══════════════════════════════════════════════════════════════════════
  // MAGE
  // ═══════════════════════════════════════════════════════════════════════
  void _drawMage(Canvas canvas, double px, int tier, double dy) {
    // Orb glow (behind, so drawn first)
    final orbGlowPaint = Paint()
      ..color = _mageGlow.withValues(alpha: 0.35 + breathT * 0.2)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, px * 2);
    canvas.drawCircle(
      Offset(13 * px, (9 + dy / px) * px),
      px * 1.8,
      orbGlowPaint,
    );

    // ── HEAD ──
    _block(canvas, px, 6, 2, 4, 4, _skin, offsetY: dy);
    _block(canvas, px, 6, 2, 4, 1, _hair, offsetY: dy); // hair top
    _block(canvas, px, 5, 3, 1, 1, _hair, offsetY: dy); // hair left
    _block(canvas, px, 10, 3, 1, 1, _hair, offsetY: dy); // hair right
    _px(canvas, px, 7, 4, _eye, offsetY: dy);
    _px(canvas, px, 9, 4, _eye, offsetY: dy);

    // ── WIZARD HAT by tier ──
    if (tier == 0) {
      // Simple pointy cloth hat
      _block(canvas, px, 6, 0, 4, 2, _mageRobe, offsetY: dy);
      _px(canvas, px, 7, 0, _mageAcc, offsetY: dy);
      _block(canvas, px, 5, 1, 6, 1, _mageRobe, offsetY: dy);
    } else if (tier == 1) {
      _block(canvas, px, 7, 0, 2, 1, _mageAcc, offsetY: dy); // tip
      _block(canvas, px, 6, 1, 4, 1, _mageRobe, offsetY: dy);
      _block(canvas, px, 5, 2, 6, 1, _mageRobe, offsetY: dy); // wide brim
    } else if (tier == 2) {
      _block(canvas, px, 7, 0, 2, 1, _mageAcc, offsetY: dy);
      _px(canvas, px, 8, 0, MedievalTheme.goldLight, offsetY: dy); // star
      _block(canvas, px, 6, 1, 4, 1, _mageRobe, offsetY: dy);
      _block(canvas, px, 4, 2, 8, 1, _mageRobe, offsetY: dy); // wide brim
      _px(canvas, px, 7, 1, _mageAcc, offsetY: dy);
    } else {
      // Epic archmage crown-hat
      _block(canvas, px, 7, 0, 2, 1, MedievalTheme.goldLight, offsetY: dy);
      _block(canvas, px, 6, 1, 4, 1, _mageAcc, offsetY: dy);
      _block(canvas, px, 4, 2, 8, 1, _mageRobe, offsetY: dy);
      _block(canvas, px, 4, 2, 8, 1, MedievalTheme.gold.withValues(alpha: 0.5), offsetY: dy);
      _px(canvas, px, 5, 2, MedievalTheme.gold, offsetY: dy);
      _px(canvas, px, 11, 2, MedievalTheme.gold, offsetY: dy);
    }

    // ── ROBE BODY ──
    _block(canvas, px, 5, 6, 6, 7, _mageRobe, offsetY: dy);
    // Robe accents by tier
    if (tier >= 1) {
      _block(canvas, px, 7, 6, 2, 7, _mageAcc.withValues(alpha: 0.4), offsetY: dy); // stripe
    }
    if (tier >= 2) {
      _block(canvas, px, 5, 6, 6, 1, MedievalTheme.gold.withValues(alpha: 0.5), offsetY: dy); // collar gold
    }
    if (tier == 3) {
      _block(canvas, px, 5, 12, 6, 1, MedievalTheme.gold.withValues(alpha: 0.5), offsetY: dy); // hem gold
      _px(canvas, px, 8, 9, MedievalTheme.goldLight, offsetY: dy); // rune gem
    }

    // ── SLEEVES / ARMS ──
    _block(canvas, px, 3, 7, 2, 4, _mageRobe, offsetY: dy); // left sleeve
    _block(canvas, px, 11, 7, 2, 4, _mageRobe, offsetY: dy); // right sleeve — staff side
    _block(canvas, px, 3, 10, 2, 1, _skin, offsetY: dy); // left hand
    _block(canvas, px, 11, 10, 2, 1, _skin, offsetY: dy); // right hand (gripping staff)

    // ── ROBE SKIRT / LEGS ──
    _block(canvas, px, 5, 13, 6, 2, _mageRobe, offsetY: dy);
    _block(canvas, px, 6, 14, 1, 1, _hair, offsetY: dy); // left boot peek
    _block(canvas, px, 9, 14, 1, 1, _hair, offsetY: dy); // right boot peek

    // ── STAFF ──
    final staffColor = tier < 3 ? _rngLeather : MedievalTheme.gold;
    _block(canvas, px, 13, 4, 1, 10, staffColor, offsetY: dy); // shaft
    _px(canvas, px, 13, 4, _mageGlow, offsetY: dy); // orb
    if (tier >= 2) {
      _px(canvas, px, 12, 4, _mageAcc, offsetY: dy); // orb wing l
      _px(canvas, px, 14, 4, _mageAcc, offsetY: dy); // orb wing r
    }

    // Neck
    _block(canvas, px, 7, 6, 2, 1, _skin, offsetY: dy);
  }

  // ═══════════════════════════════════════════════════════════════════════
  // RANGER
  // ═══════════════════════════════════════════════════════════════════════
  void _drawRanger(Canvas canvas, double px, int tier, double dy) {
    // ── HEAD ──
    _block(canvas, px, 6, 3, 4, 3, _skin, offsetY: dy);
    _px(canvas, px, 7, 4, _eye, offsetY: dy);
    _px(canvas, px, 9, 4, _eye, offsetY: dy);
    _block(canvas, px, 6, 3, 4, 1, _hair, offsetY: dy);
    _block(canvas, px, 6, 5, 4, 1, _skinSh, offsetY: dy); // chin

    // Hood / Cap by tier
    if (tier == 0) {
      // Simple hood outline
      _block(canvas, px, 5, 2, 6, 2, _rngGreen, offsetY: dy);
      _px(canvas, px, 5, 4, _rngGreen, offsetY: dy);
      _px(canvas, px, 10, 4, _rngGreen, offsetY: dy);
    } else if (tier == 1) {
      _block(canvas, px, 5, 1, 6, 2, _rngGreen, offsetY: dy);
      _block(canvas, px, 5, 3, 1, 2, _rngGreen, offsetY: dy);
      _block(canvas, px, 10, 3, 1, 2, _rngGreen, offsetY: dy);
    } else if (tier == 2) {
      _block(canvas, px, 5, 1, 6, 2, _rngGreen, offsetY: dy);
      _block(canvas, px, 4, 2, 1, 2, _rngGreen, offsetY: dy); // deep hood left
      _block(canvas, px, 11, 2, 1, 2, _rngGreen, offsetY: dy);
      _px(canvas, px, 8, 1, _rngQuiv, offsetY: dy); // hood pin
    } else {
      _block(canvas, px, 5, 0, 6, 3, _rngGreen, offsetY: dy);
      _block(canvas, px, 4, 2, 1, 3, _rngGreen, offsetY: dy);
      _block(canvas, px, 11, 2, 1, 3, _rngGreen, offsetY: dy);
      _block(canvas, px, 6, 0, 4, 1, MedievalTheme.gold.withValues(alpha: 0.5), offsetY: dy); // trim
    }

    // ── NECK ──
    _block(canvas, px, 7, 6, 2, 1, _skin, offsetY: dy);

    // ── BODY ──
    _block(canvas, px, 5, 7, 6, 5, _rngGreen, offsetY: dy);
    if (tier >= 1) {
      // Leather vest overlay
      _block(canvas, px, 6, 7, 4, 5, _rngLeather, offsetY: dy);
      _block(canvas, px, 5, 7, 1, 5, _rngGreen, offsetY: dy);
      _block(canvas, px, 10, 7, 1, 5, _rngGreen, offsetY: dy);
    }
    if (tier >= 2) {
      _block(canvas, px, 6, 7, 4, 1, MedievalTheme.gold.withValues(alpha: 0.4), offsetY: dy); // buckle
    }
    if (tier == 3) {
      _block(canvas, px, 5, 7, 6, 1, MedievalTheme.gold.withValues(alpha: 0.5), offsetY: dy);
      _block(canvas, px, 5, 11, 6, 1, MedievalTheme.gold.withValues(alpha: 0.5), offsetY: dy);
      _px(canvas, px, 8, 9, MedievalTheme.goldLight, offsetY: dy); // amulet
    }

    // ── ARMS ──
    _block(canvas, px, 3, 7, 2, 5, _rngGreen, offsetY: dy); // left arm (bow arm)
    _block(canvas, px, 11, 7, 2, 5, _rngGreen, offsetY: dy); // right arm
    _block(canvas, px, 3, 11, 2, 1, _skin, offsetY: dy);
    _block(canvas, px, 11, 11, 2, 1, _skin, offsetY: dy);

    // ── LEGS ──
    _block(canvas, px, 5, 12, 2, 3, _rngLeather, offsetY: dy);
    _block(canvas, px, 9, 12, 2, 3, _rngLeather, offsetY: dy);
    _block(canvas, px, 5, 14, 2, 1, _rngGreen, offsetY: dy); // boot
    _block(canvas, px, 9, 14, 2, 1, _rngGreen, offsetY: dy);

    // ── BOW (left side) ──
    final bowColor = tier < 3 ? _rngLeather : MedievalTheme.gold;
    _px(canvas, px, 2, 6, bowColor, offsetY: dy);  // bow top
    _px(canvas, px, 1, 8, bowColor, offsetY: dy);
    _px(canvas, px, 2, 10, bowColor, offsetY: dy);
    _px(canvas, px, 2, 12, bowColor, offsetY: dy); // bow bottom
    _block(canvas, px, 2, 7, 1, 5, bowColor, offsetY: dy); // bow limb left
    _px(canvas, px, 2, 9, _white, offsetY: dy); // string

    // ── QUIVER (right back) ──
    _block(canvas, px, 12, 7, 1, 4, _rngQuiv, offsetY: dy);
    _px(canvas, px, 12, 7, _warRed, offsetY: dy); // arrow top
    if (tier >= 1) _px(canvas, px, 11, 7, _warRed, offsetY: dy);
  }

  // ═══════════════════════════════════════════════════════════════════════
  // CLERIC
  // ═══════════════════════════════════════════════════════════════════════
  void _drawCleric(Canvas canvas, double px, int tier, double dy) {
    // Holy glow aura (drawn behind)
    if (tier >= 2) {
      final holGlowPaint = Paint()
        ..color = MedievalTheme.gold.withValues(alpha: 0.15 + breathT * 0.1)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, px * 3);
      canvas.drawCircle(
        Offset(8 * px, (8 + dy / px) * px),
        px * 6,
        holGlowPaint,
      );
    }

    // ── HEAD ──
    _block(canvas, px, 6, 3, 4, 3, _skin, offsetY: dy);
    _px(canvas, px, 7, 4, _eye, offsetY: dy);
    _px(canvas, px, 9, 4, _eye, offsetY: dy);
    _block(canvas, px, 6, 5, 4, 1, _skinSh, offsetY: dy);

    // Headpiece / Coif by tier
    if (tier == 0) {
      _block(canvas, px, 5, 2, 6, 2, _clrRobe, offsetY: dy); // simple coif
      _block(canvas, px, 5, 4, 1, 1, _clrRobe, offsetY: dy);
      _block(canvas, px, 10, 4, 1, 1, _clrRobe, offsetY: dy);
    } else if (tier == 1) {
      _block(canvas, px, 5, 2, 6, 2, _clrBlue, offsetY: dy); // blue cowl
      _block(canvas, px, 5, 4, 1, 1, _clrBlue, offsetY: dy);
      _block(canvas, px, 10, 4, 1, 1, _clrBlue, offsetY: dy);
      _px(canvas, px, 8, 2, _clrGold, offsetY: dy); // cross on cowl
    } else if (tier == 2) {
      _block(canvas, px, 5, 1, 6, 3, _clrBlue, offsetY: dy);
      _block(canvas, px, 5, 4, 1, 1, _clrBlue, offsetY: dy);
      _block(canvas, px, 10, 4, 1, 1, _clrBlue, offsetY: dy);
      _px(canvas, px, 8, 1, _clrGold, offsetY: dy); // cross vertical
      _px(canvas, px, 8, 2, _clrGold, offsetY: dy);
      _px(canvas, px, 7, 2, _clrGold, offsetY: dy); // cross horizontal
      _px(canvas, px, 9, 2, _clrGold, offsetY: dy);
    } else {
      // Bishop mitre
      _block(canvas, px, 6, 0, 4, 3, _clrRobe, offsetY: dy);
      _block(canvas, px, 5, 2, 6, 2, _clrBlue, offsetY: dy);
      _block(canvas, px, 5, 4, 1, 1, _clrBlue, offsetY: dy);
      _block(canvas, px, 10, 4, 1, 1, _clrBlue, offsetY: dy);
      _px(canvas, px, 8, 1, _clrGold, offsetY: dy);
      _px(canvas, px, 8, 2, _clrGold, offsetY: dy);
      _px(canvas, px, 7, 2, _clrGold, offsetY: dy);
      _px(canvas, px, 9, 2, _clrGold, offsetY: dy);
      _block(canvas, px, 6, 0, 4, 1, MedievalTheme.goldLight.withValues(alpha: 0.8), offsetY: dy);
    }

    // ── NECK ──
    _block(canvas, px, 7, 6, 2, 1, _skin, offsetY: dy);

    // ── ROBE BODY ──
    _block(canvas, px, 5, 7, 6, 6, _clrRobe, offsetY: dy);
    // Mantle (blue overrobe)
    if (tier >= 1) {
      _block(canvas, px, 5, 7, 6, 1, _clrBlue, offsetY: dy); // shoulder mantle
      _block(canvas, px, 5, 7, 1, 5, _clrBlue, offsetY: dy); // mantle left panel
      _block(canvas, px, 10, 7, 1, 5, _clrBlue, offsetY: dy); // mantle right panel
    }
    if (tier >= 2) {
      _block(canvas, px, 5, 7, 6, 1, MedievalTheme.gold.withValues(alpha: 0.5), offsetY: dy); // gold mantle edge
    }
    if (tier == 3) {
      _block(canvas, px, 5, 12, 6, 1, MedievalTheme.gold.withValues(alpha: 0.5), offsetY: dy);
      _px(canvas, px, 8, 9, MedievalTheme.goldLight, offsetY: dy); // holy gem
    }

    // ── ARMS / SLEEVES ──
    _block(canvas, px, 3, 7, 2, 5, _clrRobe, offsetY: dy);
    _block(canvas, px, 11, 7, 2, 5, _clrRobe, offsetY: dy);
    _block(canvas, px, 3, 11, 2, 1, _skin, offsetY: dy);
    _block(canvas, px, 11, 11, 2, 1, _skin, offsetY: dy);

    // ── SKIRT / LEGS ──
    _block(canvas, px, 5, 13, 6, 2, _clrRobe, offsetY: dy);
    _block(canvas, px, 6, 14, 1, 1, _clrBlue, offsetY: dy);
    _block(canvas, px, 9, 14, 1, 1, _clrBlue, offsetY: dy);

    // ── HOLY SYMBOL / CROSS on chest ──
    _px(canvas, px, 8, 8, _clrGold, offsetY: dy); // centre
    _px(canvas, px, 8, 7, _clrGold, offsetY: dy); // top
    _px(canvas, px, 8, 9, _clrGold, offsetY: dy); // bottom
    _px(canvas, px, 7, 8, _clrGold, offsetY: dy); // left
    _px(canvas, px, 9, 8, _clrGold, offsetY: dy); // right

    // ── MACE / STAFF (right hand) ──
    final maceColor = tier < 3 ? _warIron : MedievalTheme.gold;
    _block(canvas, px, 13, 8, 1, 6, maceColor, offsetY: dy); // handle
    _block(canvas, px, 12, 7, 3, 2, maceColor.withValues(alpha: 0.8), offsetY: dy); // mace head
    if (tier >= 1) {
      _px(canvas, px, 13, 6, MedievalTheme.goldLight, offsetY: dy); // tip jewel
    }

    // ── SHIELD / ORB (left hand) ──
    if (tier < 2) {
      _block(canvas, px, 2, 9, 2, 3, _warIron, offsetY: dy); // simple shield
    } else {
      // Holy orb
      final orbPaint = Paint()
        ..color = _clrGold.withValues(alpha: 0.6 + breathT * 0.3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, px);
      canvas.drawCircle(
        Offset(3 * px, (10 + dy / px) * px),
        px * 1.5,
        orbPaint,
      );
      _block(canvas, px, 2, 9, 2, 2, _clrGold, offsetY: dy);
    }
  }

  @override
  bool shouldRepaint(_SpritePainter old) =>
      old.tier != tier ||
      old.breathT != breathT ||
      old.levelUpT != levelUpT ||
      old.characterClass != characterClass;
}
