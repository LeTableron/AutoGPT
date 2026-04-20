import 'dart:math';

class GeneratedPuzzle {
  final List<List<int>> puzzle;
  final List<List<int>> solution;
  const GeneratedPuzzle({required this.puzzle, required this.solution});
}

class SudokuGenerator {
  static final Random _random = Random();

  static GeneratedPuzzle generate(int clues) {
    final solution = List.generate(9, (_) => List.filled(9, 0));
    _fillBoard(solution);

    final puzzle = solution.map((row) => List<int>.from(row)).toList();
    _removeNumbers(puzzle, 81 - clues);

    return GeneratedPuzzle(puzzle: puzzle, solution: solution);
  }

  static bool _fillBoard(List<List<int>> board) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (board[row][col] == 0) {
          final nums = List.generate(9, (i) => i + 1)..shuffle(_random);
          for (final num in nums) {
            if (_isValid(board, row, col, num)) {
              board[row][col] = num;
              if (_fillBoard(board)) return true;
              board[row][col] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  static bool _isValid(List<List<int>> board, int row, int col, int num) {
    for (int i = 0; i < 9; i++) {
      if (board[row][i] == num) return false;
      if (board[i][col] == num) return false;
    }
    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[boxRow + i][boxCol + j] == num) return false;
      }
    }
    return true;
  }

  static void _removeNumbers(List<List<int>> board, int count) {
    final positions = List.generate(81, (i) => i)..shuffle(_random);
    int removed = 0;
    for (final pos in positions) {
      if (removed >= count) break;
      final row = pos ~/ 9;
      final col = pos % 9;
      if (board[row][col] != 0) {
        board[row][col] = 0;
        removed++;
      }
    }
  }
}
