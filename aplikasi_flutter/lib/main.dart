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
        fontFamily: 'Jakarta',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF164D43),
          primary: const Color(0xFF164D43),
          secondary: const Color(0xFFB94919),
          surface: const Color(0xFFFFFEFA),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F5EF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F5EF),
          foregroundColor: Color(0xFF193C35),
          centerTitle: false,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFFFEFA),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFCFD8CE)),
          ),
        ),
        cardTheme: const CardThemeData(
          elevation: 0,
          margin: EdgeInsets.symmetric(vertical: 6),
          color: Color(0xFFFFFEFA),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            side: BorderSide(color: Color(0xFFE3DFD2)),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF164D43),
            side: const BorderSide(color: Color(0xFFB9C9BF)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFB94919),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const HalamanLogin(),
    );
  }
}
