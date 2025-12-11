// lib/main.dart
import 'package:flutter/material.dart';
import 'package:pk_to_gk/Screens/splash_screen.dart';
import 'screens/home_screen.dart'; // or 'screens/national_games_screen.dart'

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "ELEMENTRY KNOWLEDGE"  ,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.lightBlue),
      home: const SplashScreen(nextScreen: HomeScreen()), // or NationalGamesScreen()
    );
  }
}
