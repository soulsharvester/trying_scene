import 'package:flutter/material.dart';
import 'scene_3d/palette/sutrah_palette.dart';
import 'ui/sutrah_game_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SutrahApp());
}

class SutrahApp extends StatelessWidget {
  const SutrahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SUTRAH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: SutrahPalette.masjidEmerald,
          primary: SutrahPalette.masjidEmerald,
          secondary: SutrahPalette.siraajGold,
          surface: SutrahPalette.sunlitIvory,
        ),
      ),
      home: SutrahGameScreen(),
    );
  }
}