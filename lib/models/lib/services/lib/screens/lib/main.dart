import 'package:flutter/material.dart';
import 'screens/radar_screen.dart';

void main() {
  runApp(const FalconEyeApp());
}

class FalconEyeApp extends StatelessWidget {
  const FalconEyeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FalconEye',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0F14),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E676),
          secondary: Colors.cyanAccent,
        ),
      ),
      home: const RadarScreen(),
    );
  }
}
