import 'package:flutter/material.dart';

class MedievalSearchBar extends StatelessWidget {
  final String? hint;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSearch;
  final VoidCallback? onFilterTap;

  const MedievalSearchBar({
    super.key,
    this.hint,
    required this.onChanged,
    this.onSearch,
    this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF140F28).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x66D4A017)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          const BoxShadow(
            color: Color(0x22D4A017),
            blurRadius: 20,
            spreadRadius: -5,
          ),
        ],
      ),
      child: TextField(
        onChanged: onChanged,
        onSubmitted: onSearch,
        style: const TextStyle(
          fontFamily: 'Crimson Text',
          fontSize: 16,
          color: Color(0xFFE8E0D0),
        ),
        decoration: InputDecoration(
          hintText: hint ?? 'Search the scrolls...',
          hintStyle: const TextStyle(
            fontFamily: 'Crimson Text',
            fontSize: 16,
            fontStyle: FontStyle.italic,
            color: Color(0xFF9A8460),
          ),
          prefixIcon: const Icon(Icons.search, color: Color(0xFFD4A017)),
          suffixIcon: onFilterTap != null
              ? IconButton(
                  icon: const Icon(Icons.filter_list, color: Color(0xFF9A8460)),
                  onPressed: onFilterTap,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
