import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/cell.dart';
import '../models/difficulty.dart';
import '../utils/sudoku_generator.dart';

class _Move {
  final int row, col;
  final int prevValue;
  final Set<int> prevNotes;
  const _Move({
    required this.row,
    required this.col,
    required this.prevValue,
    required this.prevNotes,
  });
}

class GameViewModel extends ChangeNotifier {
  List<List<Cell>> _board = [];
  List<List<int>> _solution = [];
  int? _selectedRow;
  int? _selectedCol;
  bool _notesMode = false;
  bool _gameOver = false;
  bool _gameWon = false;
  Difficulty _difficulty = Difficulty.easy;
  int _mistakes = 0;
  int _seconds = 0;
  Timer? _timer;
  final List<_Move> _history = [];
  int _hintsRemaining = 3;

  List<List<Cell>> get board => _board;
  int? get selectedRow => _selectedRow;
  int? get selectedCol => _selectedCol;
  bool get notesMode => _notesMode;
  bool get gameOver => _gameOver;
  bool get gameWon => _gameWon;
  Difficulty get difficulty => _difficulty;
  int get mistakes => _mistakes;
  int get seconds => _seconds;
  bool get canUndo => _history.isNotEmpty;
  int get hintsRemaining => _hintsRemaining;
  bool get hasGame => _board.isNotEmpty;

  String get timerText {
    final m = _seconds ~/ 60;
    final s = _seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void startNewGame(Difficulty difficulty) {
    _timer?.cancel();
    _difficulty = difficulty;
    _seconds = 0;
    _mistakes = 0;
    _gameOver = false;
    _gameWon = false;
    _selectedRow = null;
    _selectedCol = null;
    _notesMode = false;
    _history.clear();
    _hintsRemaining = 3;

    final result = SudokuGenerator.generate(difficulty.clues);
    _solution = result.solution;
    _board = List.generate(
      9,
      (r) => List.generate(9, (c) {
        final val = result.puzzle[r][c];
        return Cell(value: val, isGiven: val != 0);
      }),
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_gameOver && !_gameWon) {
        _seconds++;
        notifyListeners();
      }
    });

    notifyListeners();
  }

  void selectCell(int row, int col) {
    _selectedRow = row;
    _selectedCol = col;
    notifyListeners();
  }

  void inputNumber(int num) {
    if (_selectedRow == null || _selectedCol == null) return;
    if (_gameOver || _gameWon) return;
    final row = _selectedRow!;
    final col = _selectedCol!;
    final cell = _board[row][col];
    if (cell.isGiven) return;

    _history.add(_Move(
      row: row,
      col: col,
      prevValue: cell.value,
      prevNotes: Set.from(cell.notes),
    ));

    if (_notesMode && cell.value == 0) {
      final newNotes = Set<int>.from(cell.notes);
      if (newNotes.contains(num)) {
        newNotes.remove(num);
      } else {
        newNotes.add(num);
      }
      _board[row][col] = cell.copyWith(notes: newNotes);
    } else {
      final isError = _solution[row][col] != num;
      if (isError) _mistakes++;
      _board[row][col] = cell.copyWith(value: num, notes: {}, isError: isError);

      if (isError && _mistakes >= 3) {
        _gameOver = true;
        _timer?.cancel();
      } else {
        _checkWin();
      }
    }

    notifyListeners();
  }

  void erase() {
    if (_selectedRow == null || _selectedCol == null) return;
    final row = _selectedRow!;
    final col = _selectedCol!;
    final cell = _board[row][col];
    if (cell.isGiven) return;
    if (cell.value == 0 && cell.notes.isEmpty) return;

    _history.add(_Move(
      row: row,
      col: col,
      prevValue: cell.value,
      prevNotes: Set.from(cell.notes),
    ));

    _board[row][col] = cell.copyWith(value: 0, notes: {}, isError: false);
    notifyListeners();
  }

  void undo() {
    if (_history.isEmpty) return;
    final move = _history.removeLast();
    final cell = _board[move.row][move.col];
    final restoredIsError =
        move.prevValue != 0 && _solution[move.row][move.col] != move.prevValue;
    _board[move.row][move.col] = cell.copyWith(
      value: move.prevValue,
      notes: Set.from(move.prevNotes),
      isError: restoredIsError,
    );
    notifyListeners();
  }

  void useHint() {
    if (_hintsRemaining <= 0) return;
    if (_selectedRow == null || _selectedCol == null) return;
    final row = _selectedRow!;
    final col = _selectedCol!;
    final cell = _board[row][col];
    if (cell.isGiven || cell.value == _solution[row][col]) return;

    _hintsRemaining--;
    _board[row][col] = cell.copyWith(
      value: _solution[row][col],
      notes: {},
      isError: false,
      isGiven: true,
    );
    _checkWin();
    notifyListeners();
  }

  void toggleNotesMode() {
    _notesMode = !_notesMode;
    notifyListeners();
  }

  void _checkWin() {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (_board[r][c].value != _solution[r][c]) return;
      }
    }
    _gameWon = true;
    _timer?.cancel();
  }

  bool isSameGroup(int row, int col) {
    if (_selectedRow == null || _selectedCol == null) return false;
    return row == _selectedRow ||
        col == _selectedCol ||
        (row ~/ 3 == _selectedRow! ~/ 3 && col ~/ 3 == _selectedCol! ~/ 3);
  }

  bool isSameValue(int row, int col) {
    if (_selectedRow == null || _selectedCol == null) return false;
    final selVal = _board[_selectedRow!][_selectedCol!].value;
    final cellVal = _board[row][col].value;
    return selVal != 0 && selVal == cellVal;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
