import 'dart:async';

import 'package:ludo_legends/logic/generic_pawn_logic.dart';

import 'multiplayer_dice_logic.dart';

class MultiplayerPawnLogic extends GenericPawnLogic {
  final MultiplayerDiceLogic diceLogic;
  final List<String> activeColors;

  @override
  late final Map<String, List<int>> pawnPositions;

  final List<int> safeZones = [0, 8, 13, 21, 26, 34, 39, 47];
  final Map<String, int> startOffsets = {
    'red': 39,
    'green': 0,
    'yellow': 13,
    'blue': 26,
  };

  MultiplayerPawnLogic(this.diceLogic, this.activeColors) {
    pawnPositions = {
      for (var color in activeColors) color: [-1, -1, -1, -1],
    };
  }

  int getGlobalIndex(String color, int localIndex) {
    if (localIndex < 0 || localIndex > 50) return -1;
    int start = startOffsets[color]!;
    return (start + localIndex) % 52;
  }

  Future<bool> movePawnStepByStep(
    String color,
    int pawnIndex,
    int steps,
  ) async {
    if (steps <= 0) return false;

    // If pawn is at home, move it to the start
    if (pawnPositions[color]![pawnIndex] == -1 && steps == 6) {
      pawnPositions[color]![pawnIndex] = 0;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 300));
      return false; // No kill occurred, but move is complete
    }

    // Animate the move step by step
    for (int i = 0; i < steps; i++) {
      await Future.delayed(const Duration(milliseconds: 300));
      pawnPositions[color]![pawnIndex]++;
      notifyListeners();
    }

    bool killOccurred = await checkKill(color, pawnIndex);
    return killOccurred;
  }

  Future<bool> checkKill(String color, int pawnIndex) async {
    int myPos = pawnPositions[color]![pawnIndex];
    if (myPos < 0 || myPos > 50) return false;

    int myGlobal = getGlobalIndex(color, myPos);
    if (safeZones.contains(myGlobal)) return false;

    for (var enemyColor in activeColors) {
      if (enemyColor == color) continue;

      for (int i = 0; i < 4; i++) {
        int enemyPos = pawnPositions[enemyColor]![i];
        if (enemyPos < 0 || enemyPos > 50) continue;

        int enemyGlobal = getGlobalIndex(enemyColor, enemyPos);

        if (enemyGlobal == myGlobal) {
          pawnPositions[enemyColor]![i] = -1; // Send pawn home
          notifyListeners();
          return true;
        }
      }
    }
    return false;
  }

  bool canMovePawn(String color, int pawnIndex) {
    int currentPosition = pawnPositions[color]![pawnIndex];
    int dice = diceLogic.diceValue;
    if (currentPosition == -1 && dice != 6) {
      return false;
    }
    if (currentPosition + dice > 56) {
      return false; // Cannot overshoot the home path
    }
    return true;
  }

  bool hasAnyValidMoves(String color) {
    for (int i = 0; i < 4; i++) {
      if (canMovePawn(color, i)) {
        return true;
      }
    }
    return false;
  }
}
