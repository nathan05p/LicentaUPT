import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meal.dart';
import '../providers/app_provider.dart';
import '../widgets/shared/medieval_background.dart';
import '../widgets/shared/glass_card.dart';
import '../widgets/shared/section_header.dart';
import '../services/audio_service.dart';

class NutritionGoalsScreen extends StatefulWidget {
  const NutritionGoalsScreen({super.key});

  @override
  State<NutritionGoalsScreen> createState() => _NutritionGoalsScreenState();
}

class _NutritionGoalsScreenState extends State<NutritionGoalsScreen> {
  late TextEditingController _calCtrl;
  late TextEditingController _proCtrl;
  late TextEditingController _carbCtrl;
  late TextEditingController _fatCtrl;
  late TextEditingController _waterCtrl;

  @override
  void initState() {
    super.initState();
    final goals = context.read<AppProvider>().nutritionGoals;
    _calCtrl = TextEditingController(text: goals.dailyCalories.round().toString());
    _proCtrl = TextEditingController(text: goals.proteinG.round().toString());
    _carbCtrl = TextEditingController(text: goals.carbsG.round().toString());
    _fatCtrl = TextEditingController(text: goals.fatG.round().toString());
    _waterCtrl = TextEditingController(text: goals.waterMl.round().toString());
  }

  void _saveGoals() {
    final g = NutritionGoals(
      dailyCalories: double.tryParse(_calCtrl.text) ?? 2000.0,
      proteinG: double.tryParse(_proCtrl.text) ?? 150.0,
      carbsG: double.tryParse(_carbCtrl.text) ?? 200.0,
      fatG: double.tryParse(_fatCtrl.text) ?? 65.0,
      waterMl: double.tryParse(_waterCtrl.text) ?? 2500.0,
    );
    context.read<AppProvider>().updateNutritionGoals(g);
    AudioService.instance.playSound('page_transition');
    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: GlassCard(
          borderColor: Color(0xFFFF9B00),
          child: Text('PROVISIONS SCROLL UPDATED', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFFFF9B00))),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('PROVISION GOALS', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFFFF9B00), fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFFF9B00)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          const MedievalBackground(warmLanterns: true),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SectionHeader(title: 'DAILY CALORIES', titleColor: Color(0xFFFF9B00), accentColor: Color(0xFFFF6B2B)),
                const SizedBox(height: 12),
                _buildInput('kcal', _calCtrl, Icons.local_fire_department),
                
                const SizedBox(height: 24),
                const SectionHeader(title: 'MACROS', titleColor: Color(0xFFFF9B00), accentColor: Color(0xFFFF6B2B)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildInput('Protein(g)', _proCtrl, Icons.fitness_center)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildInput('Carbs(g)', _carbCtrl, Icons.agriculture)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildInput('Fat(g)', _fatCtrl, Icons.opacity)),
                  ],
                ),

                const SizedBox(height: 24),
                const SectionHeader(title: 'DAILY WATER', titleColor: Color(0xFF5B9BD5), accentColor: Color(0xFF2E86C1)),
                const SizedBox(height: 12),
                _buildInput('Milliliters (ml)', _waterCtrl, Icons.water_drop),

                const SizedBox(height: 48),
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(colors: [Color(0xFFFF6B2B), Color(0xFFFF9B00)]),
                    boxShadow: const [BoxShadow(color: Color(0x66FF6B2B), blurRadius: 10)],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
                    onPressed: _saveGoals,
                    child: const Center(child: Text('SEAL THE COVENANT', style: TextStyle(fontFamily: 'Cinzel', color: Color(0xFF1A1208), fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 2))),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInput(String suffix, TextEditingController c, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      borderColor: const Color(0x66FF9B00),
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        style: const TextStyle(fontFamily: 'Crimson Text', color: Color(0xFFE8E0D0), fontSize: 18),
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF9A8460), size: 18),
          suffixText: suffix,
          suffixStyle: const TextStyle(fontFamily: 'Cinzel', fontSize: 10, color: Color(0xFF9A8460)),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
