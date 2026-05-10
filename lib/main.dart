import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/home/splash_screen.dart';
import 'data/models/hive/game_save_model.dart';
import 'data/models/hive/settings_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Full screen immersive mode
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Init Hive for local storage
  await Hive.initFlutter();
  Hive.registerAdapter(GameSaveModelAdapter());
  Hive.registerAdapter(SettingsModelAdapter());
  await Hive.openBox<GameSaveModel>(AppConstants.gameSaveBox);
  await Hive.openBox<SettingsModel>(AppConstants.settingsBox);

  // Firebase init (commented out until google-services.json is added)
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    const ProviderScope(
      child: CyberDriftRacerApp(),
    ),
  );
}

class CyberDriftRacerApp extends ConsumerWidget {
  const CyberDriftRacerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Cyber Drift Racer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
