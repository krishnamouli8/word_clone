import 'package:flutter/material.dart';
import 'package:word_clone/screens/home_screen.dart';

void main() {
  runApp(const WordCloneApp());
}

class WordCloneApp extends StatelessWidget {
  const WordCloneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Word Clone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD4A574), // Amber-ish match from original CSS
          primary: const Color(0xFFD97706), // Amber-600
          surface: const Color(0xFFFAFAFA), // Stone-50
          onSurface: const Color(0xFF1F2937), // Gray-800
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F5F0), // Matches body bg
        dividerColor: Colors.grey[300],
        fontFamily: 'Roboto', // Default fallback
      ),
      home: const HomeScreen(),
    );
  }
}