import 'package:flutter/material.dart';

class OnlinePlayerScreen extends StatelessWidget {
  const OnlinePlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Online Player")),
      body: const Center(child: Text("Online Player Screen")),
    );
  }
}
