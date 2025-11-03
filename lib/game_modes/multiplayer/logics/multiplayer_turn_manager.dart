import 'package:flutter/material.dart';

class MultiplayerTurnManager extends ChangeNotifier {
  /// Active colors in current game (e.g., ['red', 'blue', 'green', 'yellow'])
  final List<String> activePlayers;

  /// Index of the player currently playing
  int currentPlayerIndex = 0;

  MultiplayerTurnManager(this.activePlayers);

  /// Get the color of the current player
  String get currentPlayerColor => activePlayers[currentPlayerIndex];

  /// Move to the next player's turn
  void nextTurn() {
    currentPlayerIndex = (currentPlayerIndex + 1) % activePlayers.length;
    notifyListeners();
  }

  /// Reset to first player (used when restarting game)
  void resetTurns() {
    currentPlayerIndex = 0;
    notifyListeners();
  }

  /// Skip a player's turn if necessary
  void skipTurn(String color) {
    int index = activePlayers.indexOf(color);
    if (index == currentPlayerIndex) {
      nextTurn();
    }
  }

  /// Check if it's a particular player's turn
  bool isPlayerTurn(String color) {
    return color == currentPlayerColor;
  }

  /// For debugging or UI indication
  Color getPlayerColorHighlight(String color) {
    if (color == currentPlayerColor) {
      return Colors.greenAccent;
    }
    return Colors.grey.shade300;
  }
}
