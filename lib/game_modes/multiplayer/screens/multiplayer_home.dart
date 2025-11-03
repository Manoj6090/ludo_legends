import 'package:flutter/material.dart';

import 'game_screen_multiplayer.dart';

class MultiplayerHomeScreen extends StatefulWidget {
  const MultiplayerHomeScreen({super.key});

  @override
  State<MultiplayerHomeScreen> createState() => _MultiplayerHomeScreenState();
}

class _MultiplayerHomeScreenState extends State<MultiplayerHomeScreen> {
  final Map<String, bool> _selectedColors = {
    'red': false,
    'blue': false,
    'green': false,
    'yellow': false,
  };

  void _toggleSelection(String color) {
    setState(() {
      _selectedColors[color] = !_selectedColors[color]!;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedPlayers = _selectedColors.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    return Scaffold(
      backgroundColor: Colors.lightBlue[100],
      appBar: AppBar(
        title: const Text("Local Multiplayer"),
        centerTitle: true,
        backgroundColor: Colors.lightBlueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "Select Players",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            // Player selection grid
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: _selectedColors.keys.map((color) {
                  final bool isSelected = _selectedColors[color]!;
                  final Color tileColor;
                  switch (color) {
                    case 'red':
                      tileColor = Colors.redAccent;
                      break;
                    case 'blue':
                      tileColor = Colors.blueAccent;
                      break;
                    case 'green':
                      tileColor = Colors.greenAccent;
                      break;
                    case 'yellow':
                      tileColor = Colors.amberAccent;
                      break;
                    default:
                      tileColor = Colors.grey;
                  }

                  return GestureDetector(
                    onTap: () => _toggleSelection(color),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      decoration: BoxDecoration(
                        color: isSelected ? tileColor : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: tileColor, width: 3),
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: tileColor.withOpacity(0.4),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          color.toUpperCase(),
                          style: TextStyle(
                            fontSize: 22,
                            color: isSelected ? Colors.white : tileColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 10),

            // Start Game button
            ElevatedButton(
              onPressed: selectedPlayers.length >= 2
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GameScreenMultiplayer(
                            activeColors: selectedPlayers,
                          ),
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                disabledBackgroundColor: Colors.grey,
                minimumSize: const Size(200, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Start Game",
                style: TextStyle(fontSize: 20, color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
