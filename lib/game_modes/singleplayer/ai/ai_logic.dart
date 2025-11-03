// lib/logic/ai_logic.dart
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '/logic/dice_logic.dart';
import '/logic/pawn_logic.dart';

class AILogic {
  final DiceLogic diceLogic;
  final PawnLogic pawnLogic;
  final AnimationController aiDiceController;
  final BuildContext context;

  AILogic({
    required this.diceLogic,
    required this.pawnLogic,
    required this.aiDiceController,
    required this.context,
  });

  /// Main entry point for AI turn
  Future<void> handleAITurn() async {
    if (!pawnLogic.isAITurn() ||
        diceLogic.isRolling ||
        pawnLogic.isPawnMoving) {
      return;
    }

    pawnLogic.isPawnMoving = true;

    await Future.delayed(const Duration(seconds: 1));

    if (!context.mounted || !pawnLogic.isAITurn()) {
      pawnLogic.isPawnMoving = false;
      return;
    }

    await diceLogic.rollDice(
      controller: aiDiceController,
      playerType: PlayerType.ai,
      onRollComplete: (diceValue, playerType) async {
        await Future.delayed(const Duration(milliseconds: 600));
        await _decideAndMove(diceValue);
      },
    );
  }

  /// Core decision-making logic
  Future<void> _decideAndMove(int diceValue) async {
    String aiColor = 'yellow';
    String opponentColor = 'red';

    // If dice == 6, bring a pawn out from yard if possible
    int pawnInYard = pawnLogic.pawnPositions[aiColor]!.indexWhere(
      (p) => p == -1,
    );
    if (pawnInYard != -1 && diceValue == 6) {
      await pawnLogic.movePawnStepByStep(aiColor, pawnInYard, 6);
      diceLogic.resetDice();
      pawnLogic.isPawnMoving = false;
      return;
    }

    // Evaluate all AI pawns that can move
    List<int> movablePawns = [];
    for (int i = 0; i < 4; i++) {
      if (pawnLogic.canMove(aiColor, diceValue, pawnIndex: i)) {
        movablePawns.add(i);
      }
    }

    if (movablePawns.isEmpty) {
      // No possible move
      await Future.delayed(const Duration(milliseconds: 500));
      if (diceValue != 6) {
        pawnLogic.nextTurn();
        diceLogic.resetDice();
      }
      pawnLogic.isPawnMoving = false;
      return;
    }

    // AI scoring system for decision-making
    Map<int, double> pawnScores = {};
    final random = Random();

    for (int pawnIndex in movablePawns) {
      int currentPos = pawnLogic.pawnPositions[aiColor]![pawnIndex];
      int newPos = currentPos + diceValue;

      double score = 0;

      // ✅ Prioritize killing - Convert to global position for accuracy
      int newGlobalPos = pawnLogic.getGlobalIndex(aiColor, newPos);

      // A kill is not possible on a safe zone
      if (!pawnLogic.safeZones.contains(newGlobalPos)) {
        for (
          int oppPawnIndex = 0;
          oppPawnIndex < pawnLogic.pawnPositions[opponentColor]!.length;
          oppPawnIndex++
        ) {
          int oppPos = pawnLogic.pawnPositions[opponentColor]![oppPawnIndex];

          // Ensure opponent pawn is on the board
          if (oppPos > -1 && oppPos <= 50) {
            int oppGlobalPos = pawnLogic.getGlobalIndex(opponentColor, oppPos);
            if (newGlobalPos == oppGlobalPos) {
              score += 5; // high score for kill
            }
          }
        }
      }

      // ✅ Prefer reaching home
      if (newPos >= 56) {
        score += 4;
      }

      // ✅ Prefer safe tiles
      if (pawnLogic.safeZones.contains(newGlobalPos)) {
        score += 2;
      }

      // ✅ NEW: Encourage moving pawns that are lagging behind
      if (currentPos < 14) {
        // Higher bonus for moving pawns out of the starting area
        score += 1.5;
      } else {
        // Smaller bonus for general progress
        score += 0.5;
      }

      // ✅ Add a small random factor to make AI less predictable
      score += random.nextDouble() * 0.2;

      pawnScores[pawnIndex] = score;
    }

    int bestPawnIndex;

    // If no strategic moves are found, just move the first available pawn
    if (pawnScores.isEmpty || pawnScores.values.every((s) => s < 0.1)) {
      bestPawnIndex = movablePawns.first;
    } else {
      // Choose the pawn with highest score
      bestPawnIndex = pawnScores.entries
          .reduce((a, b) => a.value > b.value ? a : b)
          .key;
    }

    // Move that pawn
    final MoveResult moveResult = await pawnLogic.movePawnStepByStep(
      aiColor,
      bestPawnIndex,
      diceValue,
    );

    // Check for extra turn conditions
    if (diceValue != 6 && !moveResult.killOccurred && !moveResult.reachedHome) {
      pawnLogic.nextTurn();
    }

    diceLogic.resetDice();
    pawnLogic.isPawnMoving = false;
  }
}
