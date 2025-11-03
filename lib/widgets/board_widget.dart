import 'dart:math';

import 'package:flutter/material.dart';
import 'package:ludo_legends/logic/generic_pawn_logic.dart';

import 'pawn_widget.dart';

class BoardWidget extends StatelessWidget {
  final double boardSize;
  final GenericPawnLogic pawnLogic;
  final Function(String color, int pawnIndex)? onPawnTap;
  final String? currentPlayerColor;
  final bool isDiceRolled;

  const BoardWidget({
    super.key,
    required this.boardSize,
    required this.pawnLogic,
    this.onPawnTap,
    this.currentPlayerColor,
    this.isDiceRolled = false,
  });

  @override
  Widget build(BuildContext context) {
    final scale = boardSize / 500.0;
    final double pawnSize = 40 * scale;

    final pawnsByPosition = <Offset, List<Map<String, dynamic>>>{};
    final allPawns = pawnLogic.pawnPositions.keys;

    for (var color in allPawns) {
      if (pawnLogic.pawnPositions[color] == null) continue;
      for (int i = 0; i < 4; i++) {
        final position = _getPixelPosition(color, i, scale);
        pawnsByPosition.putIfAbsent(position, () => []).add({
          'color': color,
          'index': i,
        });
      }
    }

    final pawnWidgets = <Widget>[];
    final sortedKeys = pawnsByPosition.keys.toList()
      ..sort((a, b) {
        final dxComp = a.dx.compareTo(b.dx);
        if (dxComp != 0) return dxComp;
        return a.dy.compareTo(b.dy);
      });

    for (final position in sortedKeys) {
      final pawns = pawnsByPosition[position]!;
      final int pawnCount = pawns.length;
      final bool onSafeZone = _safeZoneCoordinates.any(
        (offset) =>
            (offset.dx * scale - position.dx).abs() < 1 &&
            (offset.dy * scale - position.dy).abs() < 1,
      );

      if (pawnCount == 1) {
        final pawn = pawns.first;
        pawnWidgets.add(
          _buildPawn(pawn['color'], pawn['index'], position, pawnSize, false),
        );
      } else {
        pawns.sort((a, b) {
          final colorA = a['color'] as String;
          final colorB = b['color'] as String;
          final indexA = a['index'] as int;
          final indexB = b['index'] as int;
          int colorComp = colorA.compareTo(colorB);
          if (colorComp != 0) return colorComp;
          return indexA.compareTo(indexB);
        });

        for (int i = 0; i < pawnCount; i++) {
          final pawn = pawns[i];
          final double angle = 2 * pi * i / pawnCount;
          final offsetRadius = pawnSize * 0.25;
          final offset = Offset(
            cos(angle) * offsetRadius,
            sin(angle) * offsetRadius,
          );

          pawnWidgets.add(
            _buildPawn(
              pawn['color'],
              pawn['index'],
              position + offset,
              pawnSize,
              onSafeZone,
            ),
          );
        }
      }
    }

    return Stack(
      children: [
        Image.asset(
          'assets/images/ludo_board.png',
          width: boardSize,
          height: boardSize,
          fit: BoxFit.cover,
        ),
        ...pawnWidgets,
      ],
    );
  }

  Widget _buildPawn(
    String color,
    int index,
    Offset position,
    double pawnSize,
    bool animateScale,
  ) {
    final bool canBeTapped = currentPlayerColor == color && isDiceRolled;
    return PawnWidget(
      key: ValueKey('$color-$index'),
      colorImage: 'assets/images/token_$color.png',
      top: position.dy,
      left: position.dx,
      height: pawnSize,
      isActive: currentPlayerColor == color,
      moveDuration: const Duration(milliseconds: 300),
      animateScale: animateScale,
      onTap: canBeTapped ? () => onPawnTap?.call(color, index) : null,
    );
  }

  Offset _getPixelPosition(String color, int pawnIndex, double scale) {
    int step = pawnLogic.pawnPositions[color]![pawnIndex];
    Offset basePosition;

    if (step == -1) {
      basePosition = _homeYardCoordinates[color]![pawnIndex];
    } else if (step > 50) {
      int homePathIndex = step - 51;
      basePosition = _homePathCoordinates[color]![homePathIndex];
    } else {
      int pathIndex = (_pathStartOffsets[color]! + step) % 52;
      basePosition = _mainPathCoordinates[pathIndex];
    }
    return Offset(basePosition.dx * scale, basePosition.dy * scale);
  }
}

const Map<String, int> _pathStartOffsets = {
  'red': 39,
  'green': 0,
  'yellow': 13,
  'blue': 26,
};

const Map<String, List<Offset>> _homeYardCoordinates = {
  'red': [Offset(60, 335), Offset(110, 335), Offset(60, 390), Offset(110, 390)],
  'green': [Offset(60, 45), Offset(110, 45), Offset(60, 100), Offset(110, 100)],
  'yellow': [
    Offset(345, 45),
    Offset(400, 45),
    Offset(345, 100),
    Offset(400, 100),
  ],
  'blue': [
    Offset(345, 335),
    Offset(400, 335),
    Offset(345, 390),
    Offset(400, 390),
  ],
};

const Map<String, List<Offset>> _homePathCoordinates = {
  'red': [
    Offset(230, 415),
    Offset(230, 380),
    Offset(230, 350),
    Offset(230, 320),
    Offset(230, 290),
    Offset(230, 250),
  ],
  'green': [
    Offset(30, 230),
    Offset(60, 230),
    Offset(95, 230),
    Offset(125, 230),
    Offset(160, 230),
    Offset(190, 230),
  ],
  'yellow': [
    Offset(230, 30),
    Offset(230, 60),
    Offset(230, 95),
    Offset(230, 125),
    Offset(230, 160),
    Offset(230, 190),
  ],
  'blue': [
    Offset(415, 230),
    Offset(380, 230),
    Offset(350, 230),
    Offset(320, 230),
    Offset(290, 230),
    Offset(250, 230),
  ],
};

const List<Offset> _safeZoneCoordinates = [
  Offset(35, 190),
  Offset(198, 30),
  Offset(420, 255),
  Offset(260, 415),
];

const List<Offset> _mainPathCoordinates = [
  // 0-12 (Green path)
  Offset(35, 190),
  Offset(65, 190),
  Offset(100, 190),
  Offset(130, 190),
  Offset(160, 190),
  Offset(198, 160),
  Offset(198, 125),
  Offset(198, 95),
  Offset(198, 60),
  Offset(198, 30),
  Offset(198, 0), Offset(230, 0), Offset(260, 0),

  // 13-25 (Yellow path)
  Offset(260, 30),
  Offset(260, 60),
  Offset(260, 90),
  Offset(260, 120),
  Offset(260, 160),
  Offset(290, 190),
  Offset(325, 190),
  Offset(355, 190),
  Offset(390, 190),
  Offset(420, 190),
  Offset(455, 190), Offset(455, 220), Offset(455, 255),

  // 26-38 (Blue path)
  Offset(420, 255),
  Offset(390, 255),
  Offset(360, 255),
  Offset(325, 255),
  Offset(300, 255),
  Offset(260, 285),
  Offset(260, 325),
  Offset(260, 350),
  Offset(260, 380),
  Offset(260, 415),
  Offset(260, 450), Offset(230, 450), Offset(200, 450),

  // 39-51 (Red path)
  Offset(195, 410),
  Offset(195, 380),
  Offset(195, 350),
  Offset(195, 320),
  Offset(195, 290),
  Offset(165, 255),
  Offset(130, 255),
  Offset(100, 255),
  Offset(70, 255),
  Offset(35, 255),
  Offset(5, 250), Offset(5, 220), Offset(5, 190),
];
