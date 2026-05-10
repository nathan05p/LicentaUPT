import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final Color titleColor;
  final Color accentColor;

  const SectionHeader({
    super.key, 
    required this.title,
    this.titleColor = const Color(0xFFF5C842), // Gold
    this.accentColor = const Color(0xFFD4A017), // Dim Gold
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(1.5),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.5),
                blurRadius: 4,
              )
            ]
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Cinzel',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: titleColor,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}
