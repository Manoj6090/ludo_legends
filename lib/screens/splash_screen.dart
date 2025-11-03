import 'package:flutter/material.dart';

import 'home_screen.dart'; // navigate after splash

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // ⏳ Navigate to HomeScreen after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// 🖼 Full background image covering the screen
          Positioned.fill(
            child: Image.asset(
              'assets/images/splash.png',
              fit: BoxFit.cover, // ✅ ensures full coverage
            ),
          ),

          /// 🎯 Optional logo or title in the center
          // Center(
          //   child: Column(
          //     mainAxisAlignment: MainAxisAlignment.center,
          //     children: [
          //       Image.asset('assets/images/ludo_logo.png', width: 120),
          //       const SizedBox(height: 20),
          //       const Text(
          //         'Ludo Legends',
          //         style: TextStyle(
          //           fontSize: 28,
          //           fontWeight: FontWeight.bold,
          //           color: Colors.white,
          //           letterSpacing: 1.2,
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }
}
