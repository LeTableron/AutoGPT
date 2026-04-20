import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/game_viewmodel.dart';

class SudokuGrid extends StatelessWidget {
  const SudokuGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final gridSize = screenWidth - 32;

    return SizedBox(
      width: gridSize,
      height: gridSize,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 9,
        ),
        itemCount: 81,
        itemBuilder: (context, index) {
          final row = index ~/ 9;
          final col = index % 9;
          return _SudokuCell(row: row, col: col);
        },
      ),
    );
  }
}

class _SudokuCell extends StatelessWidget {
  final int row, col;
  const _SudokuCell({required this.row, required this.col});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameViewModel>();
    final cell = vm.board[row][col];
    final isSelected = vm.selectedRow == row && vm.selectedCol == col;
    final isSameGroup = vm.isSameGroup(row, col);
    final isSameValue = vm.isSameValue(row, col);

    Color bgColor;
    if (isSelected) {
      bgColor = const Color(0xFF3F51B5).withOpacity(0.35);
    } else if (isSameValue) {
      bgColor = const Color(0xFF3F51B5).withOpacity(0.18);
    } else if (isSameGroup) {
      bgColor = const Color(0xFFE8EAF6);
    } else {
      bgColor = Colors.white;
    }

    const thick = BorderSide(color: Color(0xFF263238), width: 1.8);
    const thin = BorderSide(color: Color(0xFFBDBDBD), width: 0.5);

    return GestureDetector(
      onTap: () => vm.selectCell(row, col),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border(
            top: row % 3 == 0 ? thick : thin,
            left: col % 3 == 0 ? thick : thin,
            right: col == 8 ? thick : BorderSide.none,
            bottom: row == 8 ? thick : BorderSide.none,
          ),
        ),
        child: Center(
          child: cell.value != 0
              ? Text(
                  '${cell.value}',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight:
                        cell.isGiven ? FontWeight.w700 : FontWeight.w500,
                    color: cell.isError
                        ? const Color(0xFFE53935)
                        : cell.isGiven
                            ? const Color(0xFF212121)
                            : const Color(0xFF3F51B5),
                  ),
                )
              : cell.notes.isNotEmpty
                  ? _NotesWidget(notes: cell.notes)
                  : null,
        ),
      ),
    );
  }
}

class _NotesWidget extends StatelessWidget {
  final Set<int> notes;
  const _NotesWidget({required this.notes});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(1),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          3,
          (row) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(3, (col) {
              final num = row * 3 + col + 1;
              return Expanded(
                child: Center(
                  child: Text(
                    notes.contains(num) ? '$num' : '',
                    style: const TextStyle(
                      fontSize: 7.5,
                      color: Color(0xFF9E9E9E),
                      height: 1,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
