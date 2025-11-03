import 'package:flutter/material.dart';

abstract class GenericPawnLogic extends ChangeNotifier {
  Map<String, List<int>> get pawnPositions;
}
