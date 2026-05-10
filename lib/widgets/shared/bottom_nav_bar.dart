import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../screens/main_hall_screen.dart';
import '../../screens/quests_screen.dart';
import '../../screens/habits_screen.dart';
import '../../screens/tavern_screen.dart';
import '../../screens/notes_screen.dart';
import '../../services/audio_service.dart';

class BottomNavBar extends StatelessWidget {
  final int activeIndex;

  const BottomNavBar({super.key, required this.activeIndex});

  void _navigate(BuildContext context, int index) {
    if (index == activeIndex) return;
    AudioService.instance.playSound('page_transition');
    
    // We implement PushReplacement to avoid stacking memory infinitely,
    // though ideally we'd use a single scaffold with a page controller. 
    // But since the setup uses separate screens, pushing replacing is best.
    Widget screen;
    switch (index) {
      case 0: screen = const MainHallScreen(); break;
      case 1: screen = const QuestsScreen(); break;
      case 2: screen = const NotesScreen(); break;
      case 3: screen = const HabitsScreen(); break;
      case 4: screen = const TavernScreen(); break;
      default: screen = const MainHallScreen();
    }
    Navigator.pushReplacement(context, _PageRouteBuilder(screen));
  }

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
            color: const Color(0xFF141223).withOpacity(0.88),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0x668C6914), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavIcon('assets/images/icons/icon_kingdom.png', isActive: activeIndex == 0, onTap: () => _navigate(context, 0)),
              _NavIcon('assets/images/icons/icon_quests.png', isActive: activeIndex == 1, onTap: () => _navigate(context, 1)),
              _NavIcon('\ud83d\udcdc', useEmoji: true, isActive: activeIndex == 2, onTap: () => _navigate(context, 2)), 
              _NavIcon('assets/images/icons/icon_habits.png', isActive: activeIndex == 3, onTap: () => _navigate(context, 3)),
              _NavIcon('assets/images/icons/icon_tavern.png', isActive: activeIndex == 4, onTap: () => _navigate(context, 4)),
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

  const _NavIcon(this.iconPath, {required this.isActive, this.useEmoji = false, required this.onTap});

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
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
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
      ),
    );
  }
}

class _PageRouteBuilder extends PageRouteBuilder {
  final Widget page;
  _PageRouteBuilder(this.page) : super(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const curve = Curves.easeOutCubic;
      final slideAnimation = Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: curve));
      final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: animation, curve: curve));
      return FadeTransition(
        opacity: fadeAnimation,
        child: SlideTransition(position: slideAnimation, child: child),
      );
    },
    transitionDuration: const Duration(milliseconds: 350),
  );
}
