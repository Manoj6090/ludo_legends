import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';

void main() {
  runApp(const LudoLegendsApp());
}

class LudoLegendsApp extends StatelessWidget {
  const LudoLegendsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ludo Legends',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const SplashScreen(),
    );
  }
}
