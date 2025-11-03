import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ludo_legends/game_modes/singleplayer/ai/ai_logic.dart';
import 'package:ludo_legends/logic/dice_logic.dart';
import 'package:ludo_legends/logic/pawn_logic.dart';
import 'package:ludo_legends/screens/home_screen.dart';
import 'package:ludo_legends/screens/settings_screen.dart';
import 'package:ludo_legends/widgets/board_widget.dart';
import 'package:ludo_legends/widgets/turn_indicator.dart';
import 'package:provider/provider.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  File? _avatarImage;

  late AnimationController _playerDiceController;
  late AnimationController _aiDiceController;

  @override
  void initState() {
    super.initState();
    _playerDiceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _aiDiceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _playerDiceController.dispose();
    _aiDiceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _avatarImage = File(pickedFile.path);
      });
    }
  }

  void _handlePlayerDiceRoll(DiceLogic diceLogic, PawnLogic pawnLogic) async {
    if (!pawnLogic.isPlayerTurn() ||
        diceLogic.isRolling ||
        pawnLogic.isPlayerDiceRolled)
      return;

    await diceLogic.rollDice(
      controller: _playerDiceController,
      playerType: PlayerType.human,
      onRollComplete: (diceValue, playerType) async {
        pawnLogic.isPlayerDiceRolled = true;
        if (!pawnLogic.canMove('red', diceValue)) {
          await Future.delayed(const Duration(seconds: 1));
          pawnLogic.nextTurn();
          diceLogic.resetDice();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    double boardSize = min(screenWidth, screenHeight) * 0.9;
    if (boardSize > 600) boardSize = 600;

    final diceLogic = DiceLogic();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => diceLogic),
        ChangeNotifierProvider(create: (_) => PawnLogic(diceLogic)),
      ],
      child: Scaffold(
        backgroundColor: Colors.lightBlue[200],
        body: Consumer2<DiceLogic, PawnLogic>(
          builder: (context, diceLogic, pawnLogic, _) {
            final aiLogic = AILogic(
              diceLogic: diceLogic,
              pawnLogic: pawnLogic,
              aiDiceController: _aiDiceController,
              context: context,
            );
            aiLogic.handleAITurn();

            return SafeArea(
              child: Stack(
                children: [
                  Center(
                    child: BoardWidget(
                      boardSize: boardSize,
                      pawnLogic: pawnLogic,
                      currentPlayerColor: pawnLogic.currentColor,
                      isDiceRolled: pawnLogic.isPlayerDiceRolled,
                      onPawnTap: (color, pawnIndex) async {
                        if (pawnLogic.isPlayerTurn() &&
                            pawnLogic.isPlayerDiceRolled) {
                          if (pawnLogic.canMove(
                            color,
                            diceLogic.diceValue,
                            pawnIndex: pawnIndex,
                          )) {
                            MoveResult result = await pawnLogic
                                .movePawnStepByStep(
                                  color,
                                  pawnIndex,
                                  diceLogic.diceValue,
                                );

                            pawnLogic.isPlayerDiceRolled = false;

                            if (!result.killOccurred &&
                                diceLogic.diceValue != 6) {
                              pawnLogic.nextTurn();
                            }
                            diceLogic.resetDice();
                          }
                        }
                      },
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: TurnIndicator(currentPlayer: pawnLogic.currentColor),
                  ),
                  Positioned(
                    bottom: 150,
                    left: 40,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: _pickImage,
                              child: CircleAvatar(
                                radius: 35,
                                backgroundImage: _avatarImage != null
                                    ? FileImage(_avatarImage!)
                                    : const AssetImage(
                                            'assets/images/player_avatar.png',
                                          )
                                          as ImageProvider,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "You",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 22),
                        if (pawnLogic.isPlayerTurn())
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: () =>
                                  _handlePlayerDiceRoll(diceLogic, pawnLogic),
                              child: RotationTransition(
                                turns: _playerDiceController,
                                child: Image.asset(
                                  'assets/images/dice/dice_${diceLogic.diceValue}.png',
                                  width: 70,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 150,
                    right: 40,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (pawnLogic.isAITurn())
                          RotationTransition(
                            turns: _aiDiceController,
                            child: Image.asset(
                              'assets/images/dice/dice_${diceLogic.diceValue}.png',
                              width: 70,
                            ),
                          ),
                        const SizedBox(width: 22),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            CircleAvatar(
                              backgroundImage: AssetImage(
                                'assets/images/ai_avatar.png',
                              ),
                              radius: 35,
                            ),
                            SizedBox(height: 10),
                            Text(
                              "AI",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 20,
                    left: 20,
                    child: GestureDetector(
                      onTap: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withAlpha(51),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blueAccent.withAlpha(128),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(8),
                        child: const Icon(
                          Icons.home,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 20,
                    right: 20,
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withAlpha(51),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blueAccent.withAlpha(128),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(8),
                        child: const Icon(
                          Icons.settings,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
