import 'dart:math';
import 'package:flutter/material.dart';

class MultiplayerDiceLogic extends ChangeNotifier {
  int _diceValue = 1;
  bool _isRolling = false;

  int get diceValue => _diceValue;
  bool get isRolling => _isRolling;

  Future<void> rollDice() async {
    _isRolling = true;
    notifyListeners();

    // Animate dice roll
    await Future.delayed(const Duration(milliseconds: 500));

    // Get random value
    _diceValue = Random().nextInt(6) + 1;
    _isRolling = false;
    notifyListeners();
  }
}
