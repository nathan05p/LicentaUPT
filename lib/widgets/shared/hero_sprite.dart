import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/character.dart';

class HeroSprite extends StatelessWidget {
  final CharacterClass heroClass;
  final bool animate;
  final double width;
  final double height;

  const HeroSprite({
    super.key,
    required this.heroClass,
    this.animate = true,
    this.width = 64,
    this.height = 64,
  });

  @override
  Widget build(BuildContext context) {
    String imagePath;
    switch (heroClass) {
      case CharacterClass.warrior: imagePath = 'assets/images/character_knight.png'; break;
      case CharacterClass.mage:    imagePath = 'assets/images/character_mage.png'; break;
      case CharacterClass.ranger:  imagePath = 'assets/images/character_ranger.png'; break;
      case CharacterClass.cleric:  imagePath = 'assets/images/character_cleric.png'; break;
    }

    Widget sprite = Image.asset(
      imagePath,
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Icon(Icons.person, size: width * 0.8, color: Colors.white24);
      },
    );

    if (animate) {
      sprite = sprite
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .moveY(begin: 0, end: -4, duration: 1500.ms, curve: Curves.easeInOut)
          .scaleXY(begin: 1.0, end: 1.02, duration: 1500.ms, curve: Curves.easeInOut);
    }

    return sprite;
  }
}
