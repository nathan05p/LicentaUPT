import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../models/meal.dart';
import '../providers/app_provider.dart';
import '../services/audio_service.dart';
import '../widgets/shared/medieval_background.dart';
import '../widgets/shared/glass_card.dart';
import '../widgets/shared/medieval_app_bar.dart';
import '../widgets/shared/bottom_nav_bar.dart';
import '../widgets/shared/section_header.dart';
import 'nutrition_goals_screen.dart';

class TavernScreen extends StatefulWidget {
  const TavernScreen({super.key});

  @override
  State<TavernScreen> createState() => _TavernScreenState();
}

class _TavernScreenState extends State<TavernScreen> {
  // Add Meal Sheet
  void _showAddMealSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _AddMealSheet(),
    );
  }

  // Quick Water Logging
  void _addWater(BuildContext context) {
    AudioService.instance.playSound('page_transition');
    context.read<AppProvider>().addWater(amountMl: 250);
    _showMedievalToast(context, 'Hydration Logged', '+250ml Water', color: const Color(0xFF5B9BD5), icon: Icons.water_drop);
  }

  void _openGoals() {
    AudioService.instance.playSound('page_transition');
    Navigator.push(context, MaterialPageRoute(builder: (_) => const NutritionGoalsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: MedievalAppBar(
        title: '🍖 THE TAVERN',
        rightAction: GestureDetector(
          onTap: _openGoals,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF140F28).withValues(alpha: 0.6),
              border: Border.all(color: const Color(0x66FF9B00)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.track_changes, size: 14, color: Color(0xFFFF9B00)),
                SizedBox(width: 4),
                Text('GOALS', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFFFF9B00), fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.only(bottom: 24.0, left: 16, right: 16),
        child: BottomNavBar(activeIndex: 4), // 4 is Tavern now
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Quick Water
          FloatingActionButton.small(
            heroTag: 'water_fab',
            onPressed: () => _addWater(context),
            backgroundColor: const Color(0xFF5B9BD5),
            child: const Icon(Icons.water_drop, color: Colors.white, size: 20),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).slideY(begin: 0, end: 0.1, duration: 1500.ms),
          const SizedBox(height: 16),
          // Add Meal
          FloatingActionButton(
            heroTag: 'meal_fab',
            onPressed: () => _showAddMealSheet(context),
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [Color(0xFFFF6B2B), Color(0xFFFF9B00)]),
                boxShadow: [BoxShadow(color: Color(0x66FF6B2B), blurRadius: 12, spreadRadius: 2)],
              ),
              child: const Icon(Icons.add, color: Color(0xFF1A1208), size: 32),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 1000.ms),
          ),
        ],
      ),
      body: Stack(
        children: [
          const MedievalBackground(warmLanterns: true),
          
          SafeArea(
            bottom: false,
            child: Consumer<AppProvider>(
              builder: (context, provider, _) {
                final today = DateTime.now();
                final meals = provider.getMealsForDate(today);
                final goals = provider.nutritionGoals;
                
                final totalCal = provider.getTodayCalories();
                final macros = provider.getTodayMacros();
                final totalWater = provider.getTodayWaterTotal();

                final calsMet = totalCal >= (goals.dailyCalories * 0.8);
                
                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 16, left: 16, right: 16),
                        child: _FireplaceWidget(goalMet: calsMet)
                            .animate().fadeIn(duration: 800.ms).slideY(begin: -0.1, end: 0),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    
                    // Daily Macros Card
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          borderColor: const Color(0x66FF6B2B),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _SummaryCol(value: '${totalCal.round()} / ${goals.dailyCalories.round()}', label: 'CALORIES', icon: '🔥', color: const Color(0xFFFF9B00)),
                                  Container(width: 1, height: 40, color: const Color(0x33FF9B00)),
                                  _SummaryCol(value: '${(totalWater / 1000).toStringAsFixed(1)} / ${(goals.waterMl / 1000).toStringAsFixed(1)}L', label: 'WATER', icon: '💧', color: const Color(0xFF5B9BD5)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Divider(color: Color(0x33FF9B00)),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _MacroCol(value: macros['protein'] ?? 0, target: goals.proteinG, label: 'PRO', color: const Color(0xFFD4A017)),
                                  _MacroCol(value: macros['carbs'] ?? 0, target: goals.carbsG, label: 'CARB', color: const Color(0xFF4CAF50)),
                                  _MacroCol(value: macros['fat'] ?? 0, target: goals.fatG, label: 'FAT', color: const Color(0xFFCC3333)),
                                ],
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 500.ms),
                      ),
                    ),
                    
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    SliverToBoxAdapter(
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: SectionHeader(title: "TODAY'S FEAST", titleColor: Color(0xFFFF9B00), accentColor: Color(0xFFFF6B2B)),
                      ).animate().fadeIn(delay: 200.ms),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    
                    if (meals.isEmpty)
                      SliverToBoxAdapter(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: GlassCard(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('🍽️', style: TextStyle(fontSize: 64, shadows: [Shadow(color: Color(0xFFFF6B2B), blurRadius: 20)])),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'The hearth is warm',
                                    style: TextStyle(fontFamily: 'Cinzel', fontSize: 18, color: Color(0xFFFF9B00)),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Log your first meal, traveler.',
                                    style: TextStyle(fontFamily: 'Crimson Text', fontStyle: FontStyle.italic, fontSize: 14, color: Color(0xFFC8B89A)),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ).animate().fadeIn(delay: 300.ms),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 120),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return _MealCard(meal: meals[index]).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, end: 0);
                            },
                            childCount: meals.length,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroCol extends StatelessWidget {
  final double value;
  final double target;
  final String label;
  final Color color;
  const _MacroCol({required this.value, required this.target, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = target > 0 ? (value / target).clamp(0.0, 1.0) : 0.0;
    return Column(
      children: [
        Text(label, style: TextStyle(fontFamily: 'Cinzel', fontSize: 10, color: color, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('${value.round()}g', style: const TextStyle(fontFamily: 'Press Start 2P', fontSize: 9, color: Color(0xFFE8E0D0))),
        const SizedBox(height: 6),
        SizedBox(
          width: 50, height: 4,
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: const Color(0xFF0D0A1A),
            color: color,
          ),
        )
      ],
    );
  }
}

class _SummaryCol extends StatelessWidget {
  final String value;
  final String label;
  final String icon;
  final Color color;
  const _SummaryCol({required this.value, required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontFamily: 'Press Start 2P', fontSize: 10, color: color)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontFamily: 'Cinzel', fontSize: 9, color: Color(0xFFC8B89A), letterSpacing: 1)),
        ],
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  final Meal meal;
  const _MealCard({required this.meal});

  @override
  Widget build(BuildContext context) {
    final timeStr = '${meal.loggedAt.hour.toString().padLeft(2, '0')}:${meal.loggedAt.minute.toString().padLeft(2, '0')}';
    
    // Quick macro string
    String macroStr = '';
    if (meal.proteinG != null || meal.carbsG != null || meal.fatG != null) {
      macroStr = '${meal.proteinG?.round()??0}p ${meal.carbsG?.round()??0}c ${meal.fatG?.round()??0}f';
    }

    return Dismissible(
      key: Key(meal.id),
      direction: DismissDirection.startToEnd,
      onDismissed: (_) {
        context.read<AppProvider>().deleteMeal(meal.id);
        _showMedievalToast(context, 'Meal Discarded', 'Removed from the logs.', color: const Color(0xFF9A8460), icon: Icons.delete);
      },
      background: GlassCard(
        backgroundColor: const Color(0xFF8B1A1A).withValues(alpha: 0.4),
        borderColor: const Color(0xFFCC3333),
        child: const Align(
          alignment: Alignment.centerLeft,
          child: Icon(Icons.delete_forever, color: Colors.white),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: GlassCard(
          padding: const EdgeInsets.all(12),
          borderColor: const Color(0x44FF9B00),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF140F28).withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0x88FF9B00)),
                ),
                child: Center(child: Text(meal.mood.icon, style: const TextStyle(fontSize: 20))),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meal.name, style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 16, color: Color(0xFFE8E0D0), fontWeight: FontWeight.bold)),
                    if (meal.courses.isNotEmpty)
                      Text('${meal.courses.length} courses', style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 12, color: Color(0xFFD4A017))),
                    if (macroStr.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(macroStr, style: const TextStyle(fontFamily: 'Cinzel', fontSize: 10, color: Color(0xFF4CAF50), fontWeight: FontWeight.bold)),
                    ]
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (meal.calories != null)
                    Text('${meal.calories?.round()}', style: const TextStyle(fontFamily: 'Press Start 2P', fontSize: 12, color: Color(0xFFFF9B00))),
                  if (meal.calories != null)
                    const Text('cal', style: TextStyle(fontFamily: 'Cinzel', fontSize: 9, color: Color(0xFFC8B89A))),
                  const SizedBox(height: 4),
                  Text(timeStr, style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 12, color: Color(0xFF9A8460))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Fireplace custom painter ───
class _FireplaceWidget extends StatefulWidget {
  final bool goalMet;
  const _FireplaceWidget({required this.goalMet});

  @override
  State<_FireplaceWidget> createState() => _FireplaceWidgetState();
}

class _FireplaceWidgetState extends State<_FireplaceWidget> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      borderColor: const Color(0x66FF6B2B),
      child: SizedBox(
        height: 160,
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _ctrl,
              builder: (ctx, _) => CustomPaint(
                painter: _FirePainter(_ctrl.value),
                child: const SizedBox.expand(),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Text(
                  widget.goalMet ? 'DAILY PROVISIONS MET' : _getTimePhrase(),
                  style: TextStyle(fontFamily: 'Cinzel', fontSize: 12, color: widget.goalMet ? const Color(0xFFF5C842) : const Color(0xFFFF9B00), letterSpacing: 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTimePhrase() {
    final h = DateTime.now().hour;
    if (h < 11) return 'MORNING FEAST';
    if (h < 15) return 'MIDDAY MEAL';
    if (h < 20) return 'EVENING BANQUET';
    return "TRAVELER'S RATION";
  }
}

class _FirePainter extends CustomPainter {
  final double t;
  _FirePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final groundY = size.height - 30;

    final archPaint = Paint()..color = const Color(0xFF8B7355);
    canvas.drawArc(Rect.fromCenter(center: Offset(cx, groundY + 10), width: 140, height: 160), math.pi, math.pi, true, archPaint);
    canvas.drawArc(Rect.fromCenter(center: Offset(cx, groundY + 10), width: 100, height: 120), math.pi, math.pi, true, Paint()..color = const Color(0xFF140F28));

    canvas.drawRect(Rect.fromCenter(center: Offset(cx, groundY - 5), width: 60, height: 10), Paint()..color = const Color(0xFF4A3018));
    
    _drawFlameLayer(canvas, cx, groundY, 1.0, 1.0, const Color(0xFFCC3300), 0.0);
    _drawFlameLayer(canvas, cx, groundY, 0.7, 0.8, const Color(0xFFFF6B2B), 0.5);
    _drawFlameLayer(canvas, cx, groundY, 0.4, 0.5, const Color(0xFFFFD700), 1.0);

    final rng = math.Random(42 + (t * 5).round());
    final emberPaint = Paint()..color = const Color(0xFFFF8C00);
    for (int i = 0; i < 6; i++) {
        final ex = cx + (rng.nextDouble() - 0.5) * 60;
        final ey = groundY - 20 - rng.nextDouble() * 60 * (1 + t);
        final er = 1.0 + rng.nextDouble() * 2;
        emberPaint.color = Color.lerp(const Color(0xFFFF4500), const Color(0xFFFFD700), rng.nextDouble())!.withValues(alpha: 0.5 + t * 0.5);
        canvas.drawCircle(Offset(ex, ey), er, emberPaint);
    }
    
    final smokeT = (t + 0.5) % 1.0;
    canvas.drawCircle(Offset(cx + math.sin(smokeT * math.pi) * 10, groundY - 80 - smokeT * 40), 15 + smokeT * 10, Paint()..color = const Color(0x11FFFFFF)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
  }

  void _drawFlameLayer(Canvas canvas, double cx, double groundY, double wF, double hF, Color c, double phaseOff) {
    final flicker = math.sin(t * math.pi * 2 + phaseOff);
    final w = 40 * wF * (0.9 + flicker * 0.1);
    final h = 80 * hF * (0.9 + flicker * 0.15);
    final sway = flicker * 5 * wF;
    final path = Path();
    path.moveTo(cx - w + sway, groundY - 10);
    path.quadraticBezierTo(cx - w * 0.5 + sway, groundY - h * 0.8, cx + sway, groundY - h);
    path.quadraticBezierTo(cx + w * 0.5 + sway, groundY - h * 0.8, cx + w + sway, groundY - 10);
    path.close();
    canvas.drawPath(path, Paint()..color = c.withValues(alpha: 0.9)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
  }

  @override
  bool shouldRepaint(_FirePainter old) => old.t != t;
}

// ─── Add Meal Bottom Sheet ───
class _AddMealSheet extends StatefulWidget {
  const _AddMealSheet();
  @override
  State<_AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends State<_AddMealSheet> {
  final _nameCtrl = TextEditingController();
  final _calCtrl = TextEditingController();
  final _proCtrl = TextEditingController();
  final _carbCtrl = TextEditingController();
  final _fatCtrl = TextEditingController();
  final _waterCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  
  MealMood? _mood;

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    
    final meal = Meal(
      name: name,
      mealTime: mealTimeFromHour(DateTime.now().hour),
      calories: double.tryParse(_calCtrl.text),
      proteinG: double.tryParse(_proCtrl.text),
      carbsG: double.tryParse(_carbCtrl.text),
      fatG: double.tryParse(_fatCtrl.text),
      waterMl: double.tryParse(_waterCtrl.text),
      notes: _notesCtrl.text.trim(),
      mood: _mood ?? MealMood.good,
    );
    
    context.read<AppProvider>().addMeal(meal);
    
    // Auto log water if included
    final waterVal = double.tryParse(_waterCtrl.text);
    if (waterVal != null && waterVal > 0) {
      context.read<AppProvider>().addWater(amountMl: waterVal);
    }

    AudioService.instance.playSound('page_transition');
    Navigator.pop(context);
    _showMedievalToast(context, 'ADDED TO FEAST', 'Your table grows richer.', color: const Color(0xFFFF9B00), icon: Icons.restaurant);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: const Color(0xFF140F28).withValues(alpha: 0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: const Border(top: BorderSide(color: Color(0xFFFF6B2B), width: 1.5)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            Center(child: Container(width: 48, height: 6, decoration: BoxDecoration(color: const Color(0xFFFF6B2B), borderRadius: BorderRadius.circular(3)))),
            const SizedBox(height: 16),
            const Text('RECORD FEAST', style: TextStyle(fontFamily: 'Cinzel', fontSize: 20, color: Color(0xFFFF9B00), fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildInput('Meal / Feast Name', _nameCtrl),
                    const SizedBox(height: 16),
                    
                    const SectionHeader(title: 'NUTRITION', titleColor: Color(0xFFFF9B00), accentColor: Color(0xFFFF6B2B)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(flex: 2, child: _buildInput('Total Calories', _calCtrl, num: true)),
                        const SizedBox(width: 8),
                        Expanded(flex: 2, child: _buildInput('+Water (ml)', _waterCtrl, num: true)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _buildInput('Protein(g)', _proCtrl, num: true)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildInput('Carbs(g)', _carbCtrl, num: true)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildInput('Fat(g)', _fatCtrl, num: true)),
                      ],
                    ),
                    const SizedBox(height: 24),

                    const SectionHeader(title: 'HOW DO YOU FEEL?', titleColor: Color(0xFFFF9B00), accentColor: Color(0xFFFF6B2B)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: MealMood.values.map((m) {
                        final isSel = _mood == m;
                        return GestureDetector(
                          onTap: () => setState(() => _mood = m),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSel ? const Color(0xFFFF9B00).withValues(alpha: 0.2) : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(color: isSel ? const Color(0xFFFF9B00) : const Color(0x66FF6B2B)),
                            ),
                            child: Text(m.icon, style: const TextStyle(fontSize: 24)),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),
                    _buildInput('Notes (optional)', _notesCtrl, maxLines: 2),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(colors: [Color(0xFFFF6B2B), Color(0xFFFF9B00)]),
                  boxShadow: const [BoxShadow(color: Color(0x66FF6B2B), blurRadius: 12)],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
                  onPressed: _submit,
                  child: const Center(child: Text('SERVE IT UP', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFF1A1208), fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 2))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController controller, {int maxLines = 1, bool num = false}) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      borderColor: const Color(0x66FF6B2B),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: num ? TextInputType.number : TextInputType.text,
        style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0), fontSize: 16),
        cursorColor: const Color(0xFFFF9B00),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: TextStyle(color: const Color(0xFF9A8460).withValues(alpha: 0.6), fontSize: 14),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

void _showMedievalToast(BuildContext context, String title, String subtitle, {required Color color, required IconData icon}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      duration: const Duration(seconds: 3),
      content: GlassCard(
        borderColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: TextStyle(fontFamily: 'Cinzel', fontSize: 16, color: color, fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(fontFamily: 'Crimson Text', fontSize: 14, color: Color(0xFFE8E0D0))),
              ],
            )
          ],
        ),
      ).animate().slideY(begin: 1.0, end: 0, duration: 400.ms, curve: Curves.easeOutBack),
    ),
  );
}
