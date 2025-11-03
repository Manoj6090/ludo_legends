import 'dart:math';

import 'package:flutter/material.dart';

enum PlayerType { human, ai }

class DiceLogic extends ChangeNotifier {
  int diceValue = 1;
  bool isRolling = false;
  PlayerType currentPlayer = PlayerType.human;
  bool extraTurn = false;

  /// Rolls the dice with animation and returns the final value
  Future<void> rollDice({
    required AnimationController controller,
    required Function(int, PlayerType) onRollComplete,
    required PlayerType playerType,
  }) async {
    if (isRolling) return;

    isRolling = true;
    controller.repeat();
    notifyListeners();

    // Animate dice rolling
    for (int i = 0; i < 10; i++) {
      diceValue = Random().nextInt(6) + 1;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 80));
    }

    // Final dice value
    diceValue = Random().nextInt(6) + 1;

    isRolling = false;
    controller.stop();
    notifyListeners();

    // Return the final dice value and current player
    onRollComplete(diceValue, currentPlayer);
  }

  /// Call when a pawn is killed — current player gets extra turn
  void grantExtraTurn() {
    extraTurn = true;
    notifyListeners();
  }

  /// Switch turn (if no extra turn)
  void switchTurn() {
    if (extraTurn) {
      extraTurn = false; // consume the bonus
      return;
    }

    currentPlayer = currentPlayer == PlayerType.human
        ? PlayerType.ai
        : PlayerType.human;
    notifyListeners();
  }

  /// Reset dice to default
  void resetDice() {
    diceValue = 1;
    notifyListeners();
  }
}
