import 'dart:math';

import 'package:flutter/material.dart';

class GameLogic extends ChangeNotifier {
  int diceValue = 1;
  bool isRolling = false;
  int currentPlayerIndex = 0; // 0 - Red, 1 - Blue, 2 - Green, 3 - Yellow
  List<int> pawnPositions = [
    0,
    0,
    0,
    0,
  ]; // Each player’s pawn position on board path
  final Random _random = Random();

  // Roll dice with animation effect
  Future<void> rollDice() async {
    if (isRolling) return;
    isRolling = true;

    for (int i = 0; i < 10; i++) {
      diceValue = _random.nextInt(6) + 1;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 100));
    }

    isRolling = false;
    notifyListeners();
  }

  // Move pawn along the board path
  void movePawn(int pawnIndex) {
    pawnPositions[pawnIndex] += diceValue;
    if (pawnPositions[pawnIndex] > 57) {
      // Max steps to home
      pawnPositions[pawnIndex] = 57;
    }
    notifyListeners();
  }

  // Change turn to next player
  void nextTurn() {
    currentPlayerIndex = (currentPlayerIndex + 1) % 4;
    notifyListeners();
  }
}
