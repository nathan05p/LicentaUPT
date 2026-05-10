import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/medieval_theme.dart';

// ─── Decorative Divider ───────────────────────────────────────────
class MedievalDivider extends StatelessWidget {
  final String? label;
  const MedievalDivider({super.key, this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: MedievalTheme.borderGold.withValues(alpha: 0.5))),
        if (label != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(label!, style: MedievalTheme.label),
          ),
          Expanded(child: Container(height: 1, color: MedievalTheme.borderGold.withValues(alpha: 0.5))),
        ],
      ],
    );
  }
}

// ─── XP Bar ───────────────────────────────────────────────────────
class XpBar extends StatelessWidget {
  final double progress;       // 0.0 – 1.0
  final int currentXp;
  final int maxXp;
  final int level;

  const XpBar({
    super.key,
    required this.progress,
    required this.currentXp,
    required this.maxXp,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('LEVEL $level', style: MedievalTheme.xpText),
            Text('$currentXp / $maxXp XP', style: MedievalTheme.xpText.copyWith(fontSize: 8)),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 10,
          decoration: BoxDecoration(
            color: MedievalTheme.bgDark,
            border: Border.all(color: MedievalTheme.borderGold, width: 1),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [MedievalTheme.gold, MedievalTheme.goldLight],
                ),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
              .shimmer(duration: 2.seconds, color: MedievalTheme.goldLight.withValues(alpha: 0.4)),
          ),
        ),
      ],
    );
  }
}

// ─── Medieval Button ──────────────────────────────────────────────
class MedievalButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final IconData? icon;
  final double? width;

  const MedievalButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isPrimary = true,
    this.icon,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: isPrimary
                  ? MedievalTheme.gold.withValues(alpha: 0.15)
                  : MedievalTheme.bgPanel,
              border: Border.all(
                color: isPrimary ? MedievalTheme.gold : MedievalTheme.borderGold,
                width: isPrimary ? 2 : 1,
              ),
              boxShadow: isPrimary
                  ? [BoxShadow(color: MedievalTheme.gold.withValues(alpha: 0.2), blurRadius: 12)]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: isPrimary ? MedievalTheme.gold : MedievalTheme.parchmentDim, size: 16),
                  const SizedBox(width: 8),
                ],
                Text(
                  label.toUpperCase(),
                  style: MedievalTheme.titleSmall.copyWith(
                    fontSize: 13,
                    color: isPrimary ? MedievalTheme.gold : MedievalTheme.parchmentDim,
                    letterSpacing: 2,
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

// ─── Panel Container ──────────────────────────────────────────────
class MedievalPanel extends StatelessWidget {
  final Widget child;
  final String? title;
  final EdgeInsetsGeometry? padding;
  final bool elevated;

  const MedievalPanel({
    super.key,
    required this.child,
    this.title,
    this.padding,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: elevated
          ? MedievalDecorations.panelElevated
          : MedievalDecorations.panel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Container(width: 3, height: 14, color: MedievalTheme.gold),
                  const SizedBox(width: 8),
                  Text(title!, style: MedievalTheme.titleSmall),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Divider(color: MedievalTheme.borderGold.withValues(alpha: 0.5), height: 1),
          ],
          Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }
}

// ─── Ember Badge (category/difficulty tag) ────────────────────────
class MedievalBadge extends StatelessWidget {
  final String label;
  final Color color;

  const MedievalBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1),
      ),
      child: Text(
        label.toUpperCase(),
        style: MedievalTheme.label.copyWith(color: color, fontSize: 9),
      ),
    );
  }
}

// ─── Flicker effect widget (candle/torch ambiance) ────────────────
class FlickerWidget extends StatelessWidget {
  final Widget child;
  const FlickerWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return child
      .animate(onPlay: (c) => c.repeat(reverse: true))
      .scaleXY(begin: 1.0, end: 1.03, duration: 800.ms, curve: Curves.easeInOut)
      .then()
      .scaleXY(begin: 1.03, end: 0.98, duration: 600.ms, curve: Curves.easeInOut);
  }
}

// ─── Toast Notification ───────────────────────────────────────────
class MedievalToast extends StatelessWidget {
  final String message;
  final bool isLevelUp;

  const MedievalToast({super.key, required this.message, this.isLevelUp = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: isLevelUp ? MedievalTheme.gold.withValues(alpha: 0.2) : MedievalTheme.bgPanel,
        border: Border.all(
          color: isLevelUp ? MedievalTheme.goldLight : MedievalTheme.borderGold,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isLevelUp ? MedievalTheme.gold : MedievalTheme.borderGold).withValues(alpha: 0.3),
            blurRadius: 20,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(isLevelUp ? '⚔️' : '✅', style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Flexible(child: Text(message, style: MedievalTheme.bodyMedium)),
        ],
      ),
    ).animate().slideY(begin: 1, end: 0, duration: 300.ms, curve: Curves.easeOut)
     .then(delay: 2.seconds)
     .slideY(begin: 0, end: 1, duration: 300.ms, curve: Curves.easeIn);
  }
}
