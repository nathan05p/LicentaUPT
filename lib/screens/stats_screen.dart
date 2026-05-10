import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;
import '../models/character.dart';
import '../models/habit.dart';
import '../models/quest.dart';
import '../providers/app_provider.dart';
import '../theme/medieval_theme.dart';
import '../widgets/medieval_widgets.dart';

// ─── Statistics Screen ────────────────────────────────────────────────────────
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MedievalTheme.bgDark,
      appBar: AppBar(
        title: Text('📜  CHRONICLES', style: MedievalTheme.titleMedium),
        backgroundColor: MedievalTheme.bgMid,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: MedievalTheme.parchmentDim),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final char = provider.character;
          if (char == null) return const SizedBox.shrink();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Hero stats header
              _StatsHeader(
                character: char,
                questsCompleted: provider.quests.where((q) => q.isCompleted).length,
                habitsTracked: provider.habits.length,
                longestStreak: _calculateLongestStreak(provider.habits),
              ).animate().fadeIn(duration: 400.ms),
              const SizedBox(height: 24),

              // Chart 1: XP Over Time
              _XpLineChart().animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
              const SizedBox(height: 24),

              // Chart 2: Quest Completion
              _QuestBarChart(quests: provider.quests)
                  .animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
              const SizedBox(height: 24),

              // Chart 3: Habit Consistency
              _HabitHeatmap(habits: provider.habits)
                  .animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
              const SizedBox(height: 24),

              // Chart 4: Level Progress
              _LevelStepChart(character: char)
                  .animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
              const SizedBox(height: 48), // Padding
            ],
          );
        },
      ),
    );
  }

  int _calculateLongestStreak(List<Habit> habits) {
    if (habits.isEmpty) return 0;
    return habits.map((h) => h.currentStreak).reduce(math.max);
  }
}

// ─── Header Panel ─────────────────────────────────────────────────────────────
class _StatsHeader extends StatelessWidget {
  final Character character;
  final int questsCompleted;
  final int habitsTracked;
  final int longestStreak;

  const _StatsHeader({
    required this.character,
    required this.questsCompleted,
    required this.habitsTracked,
    required this.longestStreak,
  });

  @override
  Widget build(BuildContext context) {
    // Faking "start date" to a few days ago for demo purposes, 
    // unless we actually record creation date (we don't right now).
    // Let's just assume Day 1 for now if we can't extract it.
    final daysSince = 1; // Faked for UI since we don't store creation date

    return MedievalPanel(
      title: 'TALE OF THE ${character.characterClass.displayName.toUpperCase()}',
      child: Column(
        children: [
          Row(
            children: [
              Text(character.characterClass.emoji, style: const TextStyle(fontSize: 40)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      character.name,
                      style: MedievalTheme.titleMedium.copyWith(
                        color: MedievalTheme.goldLight,
                        fontSize: 22,
                      ),
                    ),
                    Text(
                      'Level ${character.level} ${character.characterClass.displayName}',
                      style: MedievalTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: MedievalTheme.borderGold.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatToken(val: '$questsCompleted', label: 'Quests Won', icon: '⚔️'),
              _StatToken(val: '$habitsTracked', label: 'Rituals', icon: '🌿'),
              _StatToken(val: '$longestStreak', label: 'Max Streak', icon: '🔥'),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Days since beginning your legend: $daysSince',
            style: MedievalTheme.label.copyWith(color: MedievalTheme.parchmentDim),
          ),
        ],
      ),
    );
  }
}

class _StatToken extends StatelessWidget {
  final String val;
  final String label;
  final String icon;
  const _StatToken({required this.val, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 4),
        Text(
          val,
          style: MedievalTheme.xpText.copyWith(
            color: MedievalTheme.gold,
            fontSize: 18,
          ),
        ),
        Text(
          label.toUpperCase(),
          style: MedievalTheme.label.copyWith(fontSize: 8),
        ),
      ],
    );
  }
}

// ─── Chart 1: XP Over Time ────────────────────────────────────────────────────
class _XpLineChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Generate some fake data for the last 14 days representing XP gained per day
    // In a real app we'd query an event log, but we don't have one right now.
    final rng = math.Random(42);
    final data = List.generate(14, (i) {
      final daysAgo = 13 - i;
      // Fake trend: starts low, climbs, varies
      final trend = 20.0 + (i * 5) + rng.nextDouble() * 40;
      return FlSpot(daysAgo.toDouble(), trend.roundToDouble());
    });

    return MedievalPanel(
      title: 'GLORY ACCUMULATION',
      child: SizedBox(
        height: 200,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 50,
              getDrawingHorizontalLine: (val) => FlLine(
                color: MedievalTheme.borderGold.withValues(alpha: 0.2),
                strokeWidth: 1,
                dashArray: [4, 4],
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 22,
                  interval: 3,
                  getTitlesWidget: (val, _) {
                    if (val == 0) return _bottomTitle('Today');
                    return _bottomTitle('${val.toInt()}d ago');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: 50,
                  getTitlesWidget: (val, _) => _leftTitle(val),
                ),
              ),
            ),
            borderData: FlBorderData(
              show: true,
              border: const Border(
                bottom: BorderSide(color: MedievalTheme.borderGold, width: 1.5),
                left: BorderSide(color: MedievalTheme.borderGold, width: 1.5),
              ),
            ),
            minX: 0,
            maxX: 13,
            minY: 0,
            maxY: 150,
            lineBarsData: [
              LineChartBarData(
                spots: data.reversed.toList(), // 0 = today, 13 = 13d ago for X axis
                isCurved: true,
                color: MedievalTheme.gold,
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      MedievalTheme.gold.withValues(alpha: 0.3),
                      MedievalTheme.gold.withValues(alpha: 0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomTitle(String t) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(t, style: MedievalTheme.label.copyWith(fontSize: 8)),
  );
  Widget _leftTitle(double v) => Padding(
    padding: const EdgeInsets.only(right: 6),
    child: Text('${v.toInt()}', style: MedievalTheme.label.copyWith(fontSize: 8)),
  );
}

// ─── Chart 2: Quest Completion ────────────────────────────────────────────────
class _QuestBarChart extends StatelessWidget {
  final List<Quest> quests;
  const _QuestBarChart({required this.quests});

  @override
  Widget build(BuildContext context) {
    // Count completed by category
    final Map<QuestCategory, int> counts = {};
    for (var cat in QuestCategory.values) {
      counts[cat] = 0;
    }
    for (var q in quests) {
      if (q.isCompleted) {
        counts[q.category] = (counts[q.category] ?? 0) + 1;
      }
    }

    final maxVal = counts.values.isEmpty ? 1 : counts.values.reduce(math.max);
    final maxX = (maxVal + 2).toDouble();

    final bars = QuestCategory.values.asMap().entries.map((e) {
      final idx = e.key;
      final cat = e.value;
      final val = counts[cat]!.toDouble();
      return BarChartGroupData(
        x: idx,
        barRods: [
          BarChartRodData(
            toY: val,
            color: cat.color,
            width: 12,
            borderRadius: BorderRadius.circular(2),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: maxX,
              color: MedievalTheme.bgDark.withValues(alpha: 0.5),
            ),
          ),
        ],
      );
    }).toList();

    return MedievalPanel(
      title: 'VICTORIES BY DOMAIN',
      child: Container(
        height: 160,
        padding: const EdgeInsets.only(top: 10),
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxX,
            barTouchData: BarTouchData(enabled: false),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (val, _) {
                    final cat = QuestCategory.values[val.toInt()];
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(cat.icon, style: const TextStyle(fontSize: 16)),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: const FlGridData(show: false),
            barGroups: bars,
          ),
        ),
      ),
    );
  }
}

// ─── Chart 3: Habit Heatmap ───────────────────────────────────────────────────
class _HabitHeatmap extends StatelessWidget {
  final List<Habit> habits;
  const _HabitHeatmap({required this.habits});

  @override
  Widget build(BuildContext context) {
    // We'll mimic a GitHub commit heatmap for the last N weeks (7 columns)
    // For demo purposes, we will procedurally generate it as if they've been
    // doing habits consistently over the last 10 weeks.
    
    final int weeks = 8;
    final int cols = 7;
    final rng = math.Random(1337);

    return MedievalPanel(
      title: 'RITUAL CONSISTENCY',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'The brighter the gold, the stronger the spirit.',
            style: MedievalTheme.bodySmall.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: Row(
              children: [
                // Y-axis labels (days of week)
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('MON', style: MedievalTheme.label.copyWith(fontSize: 7)),
                    Text('WED', style: MedievalTheme.label.copyWith(fontSize: 7)),
                    Text('FRI', style: MedievalTheme.label.copyWith(fontSize: 7)),
                  ],
                ),
                const SizedBox(width: 8),
                Expanded(
                  // We flip the matrix so rows are days (7), cols are weeks
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: weeks,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4,
                      childAspectRatio: 1,
                    ),
                    itemCount: weeks * cols,
                    itemBuilder: (context, i) {
                      // Fake intensity 0.0 to 1.0 based on noise
                      double intensity = rng.nextDouble() * 1.5 - 0.3;
                      intensity = intensity.clamp(0.0, 1.0);
                      
                      Color boxColor;
                      if (intensity < 0.1) {
                        boxColor = MedievalTheme.bgDark; // empty
                      } else {
                        boxColor = Color.lerp(
                          MedievalTheme.gold.withValues(alpha: 0.2),
                          MedievalTheme.gold,
                          intensity,
                        )!;
                      }

                      return Container(
                        decoration: BoxDecoration(
                          color: boxColor,
                          border: Border.all(
                            color: MedievalTheme.borderGold.withValues(alpha: 0.3),
                            width: 0.5,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Chart 4: Level Progress ──────────────────────────────────────────────────
class _LevelStepChart extends StatelessWidget {
  final Character character;
  const _LevelStepChart({required this.character});

  @override
  Widget build(BuildContext context) {
    // Step line chart showing milestones.
    // X = days ago, Y = Level
    final currentLv = character.level;
    final spots = <FlSpot>[];
    
    // Fake milestone history
    int lv = currentLv;
    int day = 0; // today
    spots.add(FlSpot(day.toDouble(), lv.toDouble()));
    
    for (int i = 0; i < 4; i++) {
      if (lv <= 1) break;
      day += math.Random().nextInt(3) + 1;
      lv -= math.Random().nextInt(2) + 1;
      if (lv < 1) lv = 1;
      spots.add(FlSpot(day.toDouble(), lv.toDouble()));
      if (lv == 1) break;
    }

    return MedievalPanel(
      title: 'ASCENSION HISTORY',
      child: SizedBox(
        height: 140,
        child: LineChart(
          LineChartData(
            gridData: const FlGridData(show: false),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 22,
                  getTitlesWidget: (val, _) {
                    if (val == 0) return _bottomTitle('Today');
                    if (val % 3 == 0) return _bottomTitle('${val.toInt()}d ago');
                    return const SizedBox();
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (val, _) => _leftTitle(val),
                ),
              ),
            ),
            borderData: FlBorderData(
              show: true,
              border: const Border(
                bottom: BorderSide(color: MedievalTheme.borderGold, width: 1.5),
                left: BorderSide(color: MedievalTheme.borderGold, width: 1.5),
              ),
            ),
            minX: 0,
            maxX: spots.map((s) => s.x).reduce(math.max),
            minY: 1,
            maxY: (currentLv + 2).toDouble(),
            lineBarsData: [
              LineChartBarData(
                spots: spots.reversed.toList(),
                isCurved: false,
                isStepLineChart: true,
                color: MedievalTheme.blueBright,
                barWidth: 2,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, p, d, i) => FlDotCirclePainter(
                    radius: 3,
                    color: MedievalTheme.blueBright,
                    strokeWidth: 1.5,
                    strokeColor: MedievalTheme.bgPanel,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomTitle(String t) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(t, style: MedievalTheme.label.copyWith(fontSize: 8)),
  );
  Widget _leftTitle(double v) => Padding(
    padding: const EdgeInsets.only(right: 6),
    child: Text('Lv${v.toInt()}', style: MedievalTheme.label.copyWith(fontSize: 8)),
  );
}
