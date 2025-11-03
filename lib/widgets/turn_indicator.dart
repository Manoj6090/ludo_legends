import 'package:flutter/material.dart';

class TurnIndicator extends StatelessWidget {
  final String currentPlayer;

  const TurnIndicator({super.key, required this.currentPlayer});

  Color get playerColor {
    switch (currentPlayer) {
      case 'red':
        return Colors.redAccent;
      case 'blue':
        return Colors.blueAccent;
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.yellow;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 100),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: playerColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: playerColor, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: playerColor, size: 18),
          const SizedBox(width: 8),
          Text(
            "${currentPlayer.toUpperCase()} Player’s Turn",
            style: TextStyle(
              color: playerColor,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}
