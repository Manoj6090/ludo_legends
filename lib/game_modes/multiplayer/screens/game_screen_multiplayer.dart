import 'package:flutter/material.dart';
import 'package:ludo_legends/game_modes/multiplayer/logics/multiplayer_dice_logic.dart';
import 'package:ludo_legends/game_modes/multiplayer/logics/multiplayer_pawn_logic.dart';
import 'package:ludo_legends/game_modes/multiplayer/logics/multiplayer_turn_manager.dart';
import 'package:ludo_legends/widgets/board_widget.dart';
import 'package:provider/provider.dart';

class GameScreenMultiplayer extends StatefulWidget {
  final List<String> activeColors;

  const GameScreenMultiplayer({super.key, required this.activeColors});

  @override
  State<GameScreenMultiplayer> createState() => _GameScreenMultiplayerState();
}

class _GameScreenMultiplayerState extends State<GameScreenMultiplayer>
    with TickerProviderStateMixin {
  late MultiplayerDiceLogic diceLogic;
  late MultiplayerPawnLogic pawnLogic;
  late MultiplayerTurnManager turnManager;
  late AnimationController _diceController;

  @override
  void initState() {
    super.initState();
    diceLogic = MultiplayerDiceLogic();
    pawnLogic = MultiplayerPawnLogic(diceLogic, widget.activeColors);
    turnManager = MultiplayerTurnManager(widget.activeColors);
    _diceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    turnManager.addListener(() {
      setState(() {});
    });

    // Listen for dice rolls
    diceLogic.addListener(() {
      if (!diceLogic.isRolling) {
        // After dice roll, check for valid moves
        if (!pawnLogic.hasAnyValidMoves(turnManager.currentPlayerColor)) {
          // If no moves, automatically pass the turn
          Future.delayed(const Duration(seconds: 1), () {
            if (diceLogic.diceValue != 6) {
              turnManager.nextTurn();
            }
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _diceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    double boardSize = screenWidth < screenHeight
        ? screenWidth * 0.95
        : screenHeight * 0.8;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: diceLogic),
        ChangeNotifierProvider.value(value: pawnLogic),
        ChangeNotifierProvider.value(value: turnManager),
      ],
      child: Scaffold(
        backgroundColor: Colors.grey[200],
        appBar: AppBar(
          title: const Text('Ludo Legends - Multiplayer'),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            Center(
              child: Consumer2<MultiplayerPawnLogic, MultiplayerDiceLogic>(
                builder: (context, pawnLogic, diceLogic, child) {
                  return BoardWidget(
                    boardSize: boardSize,
                    pawnLogic: pawnLogic,
                    currentPlayerColor: turnManager.currentPlayerColor,
                    isDiceRolled:
                        !diceLogic.isRolling && diceLogic.diceValue > 0,
                    onPawnTap: (color, pawnIndex) async {
                      if (turnManager.isPlayerTurn(color) &&
                          pawnLogic.canMovePawn(color, pawnIndex)) {
                        bool killOccurred = await pawnLogic.movePawnStepByStep(
                          color,
                          pawnIndex,
                          diceLogic.diceValue,
                        );
                        if (diceLogic.diceValue != 6 && !killOccurred) {
                          turnManager.nextTurn();
                        }
                      }
                    },
                  );
                },
              ),
            ),
            ..._buildPlayerWidgets(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPlayerWidgets() {
    return widget.activeColors.map((color) {
      final isCurrentPlayer = turnManager.currentPlayerColor == color;

      double? top, bottom, left, right;
      switch (color) {
        case 'green':
          top = 150;
          left = 50;
          break;
        case 'yellow':
          top = 150;
          right = 50;
          break;
        case 'red':
          bottom = 130;
          left = 50;
          break;
        case 'blue':
          bottom = 130;
          right = 50;
          break;
      }

      return Positioned(
        top: top,
        bottom: bottom,
        left: left,
        right: right,
        child: _playerAvatar(color: color, isCurrentPlayer: isCurrentPlayer),
      );
    }).toList();
  }

  Widget _playerAvatar({required String color, required bool isCurrentPlayer}) {
    final avatarWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          backgroundColor: _getColor(color),
          radius: 25,
          child: Text(
            color.substring(0, 1).toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          color.toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ],
    );

    final diceWidget = isCurrentPlayer
        ? Consumer<MultiplayerDiceLogic>(
            builder: (context, diceLogic, child) {
              return GestureDetector(
                onTap: () async {
                  if (!diceLogic.isRolling) {
                    _diceController.forward(from: 0.0);
                    await diceLogic.rollDice();
                  }
                },
                child: RotationTransition(
                  turns: _diceController,
                  child: Image.asset(
                    'assets/images/dice/dice_${diceLogic.diceValue}.png',
                    width: 50,
                  ),
                ),
              );
            },
          )
        : const SizedBox(width: 50, height: 50); // Placeholder

    // Arrange avatar and dice in a row
    List<Widget> children;
    final spacing = const SizedBox(width: 16);

    if (color == 'green' || color == 'red') {
      // Left-side players
      children = [avatarWidget, spacing, diceWidget];
    } else {
      // Right-side players
      children = [diceWidget, spacing, avatarWidget];
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: children,
    );
  }

  Color _getColor(String color) {
    switch (color) {
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.yellow;
      default:
        return Colors.grey;
    }
  }
}
