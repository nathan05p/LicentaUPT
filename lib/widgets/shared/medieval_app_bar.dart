import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../services/audio_service.dart';

class MedievalAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? rightAction;

  const MedievalAppBar({super.key, required this.title, this.rightAction});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          height: preferredSize.height + MediaQuery.of(context).padding.top,
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
          decoration: const BoxDecoration(
            color: Color(0x880D0A1A), // Dark transparent
            border: Border(bottom: BorderSide(color: Color(0x33D4A017), width: 1)),
          ),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFFD4A017)),
                  onPressed: () {
                    AudioService.instance.playSound('page_transition');
                    Navigator.pop(context);
                  },
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Cinzel',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF5C842),
                    letterSpacing: 2.0,
                  ),
                ),
              ),
              if (rightAction != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: rightAction!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
