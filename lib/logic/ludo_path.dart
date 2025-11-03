// Defines the standard coordinates and paths for a 15x15 Ludo board grid.

class LudoPath {
  // A single, canonical path of 52 steps for the entire board, starting from Green's first step.
  static const List<List<int>> mainPath = [
    [1, 6], [2, 6], [3, 6], [4, 6], [5, 6], // Green's starting lane
    [6, 5], [6, 4], [6, 3], [6, 2], [6, 1],
    [6, 0], [7, 0], [8, 0], // Top turn
    [8, 1], [8, 2], [8, 3], [8, 4], [8, 5], // Yellow's starting lane
    [9, 6], [10, 6], [11, 6], [12, 6], [13, 6],
    [14, 6], [14, 7], [14, 8], // Right turn
    [13, 8], [12, 8], [11, 8], [10, 8], [9, 8], // Blue's starting lane
    [8, 9], [8, 10], [8, 11], [8, 12], [8, 13],
    [8, 14], [7, 14], [6, 14], // Bottom turn
    [6, 13], [6, 12], [6, 11], [6, 10], [6, 9], // Red's starting lane
    [5, 8], [4, 8], [3, 8], [2, 8], [1, 8],
    [0, 8], [0, 7],
  ];

  // The starting index into the mainPath for each color.
  static const Map<String, int> pathStartOffsets = {
    'red': 39, // Red starts 39 steps into the main path
    'green': 0, // Green starts at the beginning
    'yellow': 13, // Yellow starts 13 steps in
    'blue': 26, // Blue starts 26 steps in
  };

  // The final 6-step home-stretch paths for each color.
  static const Map<String, List<List<int>>> homePaths = {
    'red': [
      [1, 7],
      [2, 7],
      [3, 7],
      [4, 7],
      [5, 7],
      [6, 7],
    ],
    'green': [
      [7, 1],
      [7, 2],
      [7, 3],
      [7, 4],
      [7, 5],
      [7, 6],
    ],
    'yellow': [
      [13, 7],
      [12, 7],
      [11, 7],
      [10, 7],
      [9, 7],
      [8, 7],
    ],
    'blue': [
      [7, 13],
      [7, 12],
      [7, 11],
      [7, 10],
      [7, 9],
      [7, 8],
    ],
  };

  // The coordinates for the 4 pawns in their home yards.
  static const Map<String, List<List<int>>> homeYards = {
    'red': [
      [1, 10],
      [1, 12],
      [3, 10],
      [3, 12],
    ], // Bottom-left
    'green': [
      [1, 1],
      [3, 1],
      [1, 3],
      [3, 3],
    ], // Top-left
    'yellow': [
      [10, 1],
      [10, 3],
      [12, 1],
      [12, 3],
    ], // Top-right
    'blue': [
      [10, 10],
      [12, 10],
      [10, 12],
      [12, 12],
    ], // Bottom-right
  };
}
