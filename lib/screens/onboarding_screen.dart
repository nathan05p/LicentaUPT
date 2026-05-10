import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/medieval_theme.dart';
import '../widgets/shared/glass_card.dart';
import '../widgets/shared/medieval_background.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: 'A NEW LEGEND',
      description: 'Your journey from commoner to emperor begins here. Every real-world victory earns you glory in the realm.',
      icon: 'assets/images/icons/icon_kingdom.png',
    ),
    OnboardingData(
      title: 'QUESTS & RITUALS',
      description: 'Conquer your tasks as Quests and maintain your habits as Rituals. Gain XP and evolve your character class.',
      icon: 'assets/images/icons/icon_quests.png',
    ),
    OnboardingData(
      title: 'BUILD YOUR EMPIRE',
      description: 'As you level up, witness your humble hovel transform into a sprawling empire. Your growth is your kingdom\'s growth.',
      icon: 'assets/images/icons/icon_habits.png',
    ),
  ];

  void _next() {
    if (_currentPage == _pages.length - 1) {
      _finish();
    } else {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutQuart,
      );
    }
  }

  void _finish() async {
    await context.read<AppProvider>().completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Dynamic Background with the "Alive" Image
          const MedievalBackground(
            imagePath: 'assets/images/background-withPeople.png',
            opacity: 0.5,
          ),

          // 2. Main Content
          SafeArea(
            child: Column(
              children: [
                // Top Bar (Progress Dots & Skip)
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(
                          _pages.length,
                          (index) => _buildDot(index),
                        ),
                      ),
                      TextButton(
                        onPressed: _finish,
                        child: Text(
                          'SKIP',
                          style: TextStyle(
                            fontFamily: 'Cinzel',
                            color: MedievalTheme.gold.withValues(alpha: 0.7),
                            letterSpacing: 2,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Page Content
                Expanded(
                  child: PageView.builder(
                    controller: _pageCtrl,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemCount: _pages.length,
                    itemBuilder: (context, index) {
                      final page = _pages[index];
                      return _OnboardingPage(data: page);
                    },
                  ),
                ),

                // Bottom Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 48),
                  child: GestureDetector(
                    onTap: _next,
                    child: GlassCard(
                      padding: EdgeInsets.zero,
                      borderColor: MedievalTheme.gold,
                      backgroundColor: MedievalTheme.gold.withValues(alpha: 0.1),
                      child: Container(
                        height: 56,
                        width: double.infinity,
                        alignment: Alignment.center,
                        child: Text(
                          _currentPage == _pages.length - 1 ? 'CLAIM YOUR DESTINY' : 'NEXT CHAPTER',
                          style: const TextStyle(
                            fontFamily: 'Cinzel',
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ).animate(target: _currentPage == _pages.length - 1 ? 1 : 0)
                     .shimmer(duration: 2.seconds, color: Colors.white24),
                  ),
                ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.5, end: 0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    bool active = index == _currentPage;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(right: 8),
      height: 4,
      width: active ? 24 : 8,
      decoration: BoxDecoration(
        color: active ? MedievalTheme.gold : MedievalTheme.gold.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final OnboardingData data;
  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon/Image in a Glass Circle
          Container(
            width: 160,
            height: 160,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF140F28).withValues(alpha: 0.4),
              border: Border.all(color: MedievalTheme.gold.withValues(alpha: 0.5), width: 2),
              boxShadow: [
                BoxShadow(
                  color: MedievalTheme.gold.withValues(alpha: 0.2),
                  blurRadius: 30,
                  spreadRadius: 5,
                )
              ],
            ),
            child: Image.asset(data.icon, fit: BoxFit.contain),
          ).animate().scale(duration: 800.ms, curve: Curves.easeOutBack).rotate(begin: -0.1, end: 0),
          
          const SizedBox(height: 64),
          
          // Title
          Text(
            data.title,
            style: const TextStyle(
              fontFamily: 'Cinzel',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFFF5C842),
              letterSpacing: 3,
              shadows: [Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 4))],
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
          
          const SizedBox(height: 24),
          
          // Description
          GlassCard(
            padding: const EdgeInsets.all(20),
            backgroundColor: Colors.black.withValues(alpha: 0.3),
            child: Text(
              data.description,
              style: const TextStyle(
                fontFamily: 'Crimson Text',
                fontSize: 18,
                color: Color(0xFFE8E0D0),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
        ],
      ),
    );
  }
}

class OnboardingData {
  final String title;
  final String description;
  final String icon;
  OnboardingData({required this.title, required this.description, required this.icon});
}
