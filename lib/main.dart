import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'theme/medieval_theme.dart';
import 'screens/character_creation_screen.dart';
import 'screens/main_hall_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Init notifications
  await NotificationService.instance.init();

  // Dark status bar
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(const MedievalLifeOSApp());
}

class MedievalLifeOSApp extends StatelessWidget {
  const MedievalLifeOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider()..init(),
      child: MaterialApp(
        title: 'Medieval Life OS',
        debugShowCheckedModeBanner: false,
        theme: MedievalTheme.theme,
        home: const _AppGate(),
      ),
    );
  }
}

class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        // Loading
        if (provider.isLoading) {
          return const Scaffold(
            backgroundColor: MedievalTheme.bgDark,
            body: Center(
              child: CircularProgressIndicator(color: MedievalTheme.gold),
            ),
          );
        }

        // 1. Not onboarded → onboarding flow
        if (!provider.onboardingDone) {
          return const OnboardingScreen();
        }

        // 2. No character → creation flow
        if (!provider.hasCharacter) {
          return const CharacterCreationScreen();
        }

        // 3. Has character → main hub
        return const MainHallScreen();
      },
    );
  }
}
