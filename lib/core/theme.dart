import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color bg = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF12121A);
  static const Color card = Color(0xFF1A1A26);
  static const Color accent = Color(0xFFC8FF00);
  static const Color accentRed = Color(0xFFFF6B6B);
  static const Color accentBlue = Color(0xFF6B8EFF);
  static const Color textPrimary = Color(0xFFF0EEE8);
  static const Color textMuted = Color(0xFF7A7A8C);
  static const Color border = Color(0xFF2A2A3A);
}

class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.accentBlue,
        surface: AppColors.surface,
      ),
      textTheme: GoogleFonts.dmMonoTextTheme(
        ThemeData.dark().textTheme,
      ).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: false,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textMuted,
      ),
    );
  }
}

class AppConstants {
  // Personal Info
  static const String name = 'Peter Munene\nNyaga';
  static const String nameShort = 'Peter Nyaga';
  static const String title = 'Mobile Developer';
  static const String subtitle = 'Computer Scientist & Flutter Engineer';
  static const String bio =
      'Passionate mobile developer with a solid CS foundation. '
      'I craft beautiful, performant Flutter apps with clean architecture '
      'and pixel-perfect UI. Based in Kenya 🇰🇪';

  // GitHub
  static const String githubUsername = 'Pinchez9';
  static const String githubApiUrl =
      'https://api.github.com/users/Pinchez9/repos?sort=updated&per_page=30';
  static const String githubUrl = 'https://github.com/Pinchez9';

  // Contact
  static const String email = 'pmunene728@gmail.com';
  static const String whatsapp = '+254741902119';
  static const String whatsappUrl = 'https://wa.me/254741902119';
  static const String twitter = '@PincHez_petr';
  static const String twitterUrl = 'https://twitter.com/PincHez_petr';

  // Profile image path
  static const String profileImagePath = 'assets/images/profile.jpg';

  // Stats
  static const int yearsExperience = 3;
  static const int clientsCount = 12;

  // Skills
  static const List<Map<String, dynamic>> skillCategories = [
    {
      'category': 'Mobile',
      'color': 0xFFC8FF00,
      'skills': [
        {'name': 'Flutter', 'level': 0.92},
        {'name': 'Dart', 'level': 0.90},
        {'name': 'Android', 'level': 0.75},
        {'name': 'iOS', 'level': 0.70},
      ],
    },
    {
      'category': 'Backend & Cloud',
      'color': 0xFF6B8EFF,
      'skills': [
        {'name': 'Firebase', 'level': 0.85},
        {'name': 'Supabase', 'level': 0.72},
        {'name': 'REST APIs', 'level': 0.88},
        {'name': 'Node.js', 'level': 0.60},
      ],
    },
    {
      'category': 'Computer Science',
      'color': 0xFFFF6B6B,
      'skills': [
        {'name': 'Data Structures', 'level': 0.88},
        {'name': 'Algorithms', 'level': 0.82},
        {'name': 'OOP', 'level': 0.92},
        {'name': 'System Design', 'level': 0.75},
      ],
    },
    {
      'category': 'Tools & Design',
      'color': 0xFFFFB347,
      'skills': [
        {'name': 'Git & GitHub', 'level': 0.90},
        {'name': 'Figma', 'level': 0.72},
        {'name': 'VS Code', 'level': 0.95},
        {'name': 'Postman', 'level': 0.80},
      ],
    },
  ];

  static const List<Map<String, dynamic>> topSkills = [
    {'name': 'Flutter', 'level': 0.92, 'color': 0xFFC8FF00},
    {'name': 'Firebase', 'level': 0.85, 'color': 0xFF6B8EFF},
    {'name': 'Dart', 'level': 0.90, 'color': 0xFFFF6B6B},
    {'name': 'Git', 'level': 0.90, 'color': 0xFFFFB347},
  ];

  static const List<String> tags = [
    'Flutter',
    'Dart',
    'Firebase',
    'REST APIs',
    'UI/UX',
    'Computer Science',
    'Provider',
  ];
}