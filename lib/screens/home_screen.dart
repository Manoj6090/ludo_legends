import 'package:flutter/material.dart';

import '../game_modes/multiplayer/screens/multiplayer_home.dart';
import '../game_modes/singleplayer/screens/game_screen.dart';
import '../online_player/screens/online_player_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  double _titleScale = 1.0;
  double _soloButtonScale = 1.0;
  double _multiButtonScale = 1.0;
  double _onlineButtonScale = 1.0;
  double _homeIconScale = 1.0;
  double _settingsIconScale = 1.0;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      setState(() {
        _titleScale = 1.05;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset('assets/images/home_bg.png', fit: BoxFit.cover),
          ),
          Container(color: Colors.black.withAlpha(26)), // subtle overlay
          // Home Icon
          Positioned(
            top: 70,
            left: 20,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _homeIconScale = 0.95),
              onTapUp: (_) => setState(() => _homeIconScale = 1.0),
              onTapCancel: () => setState(() => _homeIconScale = 1.0),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                );
              },
              child: AnimatedScale(
                scale: _homeIconScale,
                duration: const Duration(milliseconds: 100),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(51),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blueAccent.withAlpha(128),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(8),
                  child: const Icon(Icons.home, color: Colors.white, size: 32),
                ),
              ),
            ),
          ),

          // Settings Icon
          Positioned(
            top: 70,
            right: 20,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _settingsIconScale = 0.95),
              onTapUp: (_) => setState(() => _settingsIconScale = 1.0),
              onTapCancel: () => setState(() => _settingsIconScale = 1.0),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
              child: AnimatedScale(
                scale: _settingsIconScale,
                duration: const Duration(milliseconds: 100),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(51),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blueAccent.withAlpha(128),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(8),
                  child: const Icon(
                    Icons.settings,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),

          // Main Column
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Solo & Multiplayer Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTapDown: (_) => setState(() => _soloButtonScale = 0.95),
                      onTapUp: (_) => setState(() => _soloButtonScale = 1.0),
                      onTapCancel: () => setState(() => _soloButtonScale = 1.0),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const GameScreen()),
                        );
                      },
                      child: AnimatedScale(
                        scale: _soloButtonScale,
                        duration: const Duration(milliseconds: 100),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blueAccent,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blueAccent.withAlpha(128),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Text(
                            'SOLO PLAYER',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    GestureDetector(
                      onTapDown: (_) =>
                          setState(() => _multiButtonScale = 0.95),
                      onTapUp: (_) => setState(() => _multiButtonScale = 1.0),
                      onTapCancel: () =>
                          setState(() => _multiButtonScale = 1.0),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MultiplayerHomeScreen(),
                          ),
                        );
                      },
                      child: AnimatedScale(
                        scale: _multiButtonScale,
                        duration: const Duration(milliseconds: 100),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blueAccent,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blueAccent.withAlpha(128),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Text(
                            'MULTI PLAYER',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Title with scale animation on load
                TweenAnimationBuilder(
                  tween: Tween<double>(begin: 1.0, end: _titleScale),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, double scale, child) {
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: const Text(
                    'LUDO LEGENDS',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.lightBlueAccent,
                    ),
                  ),
                ),

                const SizedBox(height: 60),

                // Online Player Button
                GestureDetector(
                  onTapDown: (_) => setState(() => _onlineButtonScale = 0.95),
                  onTapUp: (_) => setState(() => _onlineButtonScale = 1.0),
                  onTapCancel: () => setState(() => _onlineButtonScale = 1.0),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OnlinePlayerScreen(),
                      ),
                    );
                  },
                  child: AnimatedScale(
                    scale: _onlineButtonScale,
                    duration: const Duration(milliseconds: 100),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blueAccent.withAlpha(128),
                            blurRadius: 10,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: const Text(
                        'ONLINE PLAYER',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
