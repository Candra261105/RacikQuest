import 'package:flutter/material.dart';

import 'halaman/halaman_login.dart';

void main() {
  runApp(const AplikasiRacikQuest());
}

class AplikasiRacikQuest extends StatelessWidget {
  const AplikasiRacikQuest({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RacikQuest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF13A085),
          primary: const Color(0xFF13A085),
          secondary: const Color(0xFF8EDBC9),
          surface: const Color(0xFFF3FBF8),
        ),
        scaffoldBackgroundColor: const Color(0xFFF3FBF8),
        cardTheme: const CardThemeData(
          elevation: 0,
          margin: EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(22)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
      ),
      home: const HalamanLogin(),
    );
  }
}
