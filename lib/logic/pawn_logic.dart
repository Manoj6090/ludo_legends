import 'package:flutter/material.dart';
import 'package:ludo_legends/logic/dice_logic.dart';
import 'package:ludo_legends/logic/generic_pawn_logic.dart';
import 'package:ludo_legends/logic/ludo_path.dart';

class MoveResult {
  final bool killOccurred;
  final bool reachedHome;

  MoveResult({this.killOccurred = false, this.reachedHome = false});
}

class PawnLogic extends GenericPawnLogic {
  final DiceLogic diceLogic;
  PawnLogic(this.diceLogic);

  @override
  Map<String, List<int>> pawnPositions = {
    'red': [-1, -1, -1, -1],
    'yellow': [-1, -1, -1, -1],
  };

  List<String> playerOrder = ['red', 'yellow'];
  int currentPlayer = 0;

  bool isPawnMoving = false;
  bool isPlayerDiceRolled = false;

  final List<int> safeZones = [0, 8, 13, 21, 26, 34, 39, 47];

  String get currentColor => playerOrder[currentPlayer];
  bool isPlayerTurn() => currentColor == 'red';
  bool isAITurn() => currentColor == 'yellow';

  final Map<String, int> startOffsets = {'red': 39, 'yellow': 13};

  int getGlobalIndex(String color, int localIndex) {
    if (localIndex < 0 || localIndex > 50) return -1;
    int start = startOffsets[color]!;
    return (start + localIndex) % 52;
  }

  Future<MoveResult> movePawnStepByStep(
    String color,
    int pawnIndex,
    int steps,
  ) async {
    if (steps <= 0) return MoveResult();
    isPawnMoving = true;

    if (pawnPositions[color]![pawnIndex] == -1 && steps == 6) {
      pawnPositions[color]![pawnIndex] = 0;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 300));
      isPawnMoving = false;
      return MoveResult();
    }

    for (int i = 0; i < steps; i++) {
      await Future.delayed(const Duration(milliseconds: 300));
      int nextPos = pawnPositions[color]![pawnIndex] + 1;
      if (nextPos > 56) nextPos = 56;
      pawnPositions[color]![pawnIndex] = nextPos;
      notifyListeners();
    }

    final bool killOccurred = await checkKill(color, pawnIndex);
    final bool reachedHome = pawnPositions[color]![pawnIndex] == 56;

    isPawnMoving = false;
    return MoveResult(killOccurred: killOccurred, reachedHome: reachedHome);
  }

  Future<bool> checkKill(String color, int pawnIndex) async {
    int myPos = pawnPositions[color]![pawnIndex];
    if (myPos < 0 || myPos > 50) return false;

    int myGlobal = getGlobalIndex(color, myPos);
    if (safeZones.contains(myGlobal)) return false;

    for (var entry in pawnPositions.entries) {
      String enemyColor = entry.key;
      if (enemyColor == color) continue;

      for (int i = 0; i < entry.value.length; i++) {
        int enemyPos = entry.value[i];
        if (enemyPos < 0 || enemyPos > 50) continue;

        int enemyGlobal = getGlobalIndex(enemyColor, enemyPos);

        if (enemyGlobal == myGlobal) {
          await returnPawnHome(enemyColor, i);
          diceLogic.resetDice();
          return true;
        }
      }
    }
    return false;
  }

  Future<void> returnPawnHome(String color, int pawnIndex) async {
    int currentPos = pawnPositions[color]![pawnIndex];
    if (currentPos < 0) return;

    for (int i = currentPos; i >= 0; i--) {
      pawnPositions[color]![pawnIndex] = i;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 150));
    }

    pawnPositions[color]![pawnIndex] = -1;
    notifyListeners();
  }

  bool canMove(String color, int diceValue, {int? pawnIndex}) {
    if (pawnIndex != null) {
      int pos = pawnPositions[color]![pawnIndex];
      if (pos == -1 && diceValue == 6) return true;
      if (pos >= 0 && pos + diceValue <= 56) return true;
      return false;
    }

    if (pawnPositions[color]!.any((p) => p == -1) && diceValue == 6) {
      return true;
    }
    return pawnPositions[color]!.any((p) => p != -1 && p < 56);
  }

  void nextTurn() {
    currentPlayer = (currentPlayer + 1) % playerOrder.length;
    isPlayerDiceRolled = false;
    notifyListeners();
  }

  List<double> getPawnPosition(String color, int pawnIndex) {
    int step = pawnPositions[color]![pawnIndex];
    List<int> position;

    if (step == -1) {
      position = LudoPath.homeYards[color]![pawnIndex];
    } else if (step > 50) {
      final homePath = LudoPath.homePaths[color]!;
      int homePathIndex = step - 51;
      position = homePath[homePathIndex];
    } else {
      final startOffset = LudoPath.pathStartOffsets[color]!;
      int pathIndex = (startOffset + step) % LudoPath.mainPath.length;
      position = LudoPath.mainPath[pathIndex];
    }

    return position.map((e) => e.toDouble()).toList();
  }
}
