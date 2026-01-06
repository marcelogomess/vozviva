import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'shared/themes/app_theme.dart';
import 'features/game_1/presentation/pages/volume_game_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Hive (quando necessário)
  // await Hive.initFlutter();
  
  runApp(
    const ProviderScope(
      child: VozVivaApp(),
    ),
  );
}

class VozVivaApp extends StatelessWidget {
  const VozVivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VozViva',
      theme: AppTheme.lightTheme,
      home: const VolumeGamePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

