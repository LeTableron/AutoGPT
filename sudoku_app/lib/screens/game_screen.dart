import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/game_viewmodel.dart';
import '../widgets/sudoku_grid.dart';
import '../widgets/number_pad.dart';
import '../widgets/game_toolbar.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _dialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GameViewModel>().addListener(_onStateChanged);
    });
  }

  @override
  void dispose() {
    context.read<GameViewModel>().removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (!mounted || _dialogShown) return;
    final vm = context.read<GameViewModel>();
    if (vm.gameWon) {
      _dialogShown = true;
      Future.microtask(_showWinDialog);
    } else if (vm.gameOver) {
      _dialogShown = true;
      Future.microtask(_showGameOverDialog);
    }
  }

  void _showWinDialog() {
    final vm = context.read<GameViewModel>();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Félicitations !',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events_rounded, size: 64, color: Color(0xFFFFC107)),
            const SizedBox(height: 12),
            Text(
              'Résolu en ${vm.timerText}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              'Erreurs : ${vm.mistakes}/3',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Accueil'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3F51B5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.of(context).pop();
              _dialogShown = false;
              context.read<GameViewModel>().startNewGame(
                    context.read<GameViewModel>().difficulty,
                  );
            },
            child: const Text('Rejouer'),
          ),
        ],
      ),
    );
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Partie terminée',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sentiment_dissatisfied_rounded, size: 64, color: Color(0xFFE53935)),
            SizedBox(height: 12),
            Text(
              'Vous avez fait 3 erreurs.',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Accueil'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3F51B5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.of(context).pop();
              _dialogShown = false;
              context.read<GameViewModel>().startNewGame(
                    context.read<GameViewModel>().difficulty,
                  );
            },
            child: const Text('Rejouer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3F51B5),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Consumer<GameViewModel>(
          builder: (_, vm, __) => Text(
            vm.difficulty.label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        actions: [
          Consumer<GameViewModel>(
            builder: (_, vm, __) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    vm.timerText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Consumer<GameViewModel>(
        builder: (_, vm, __) {
          if (!vm.hasGame) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              const SizedBox(height: 10),
              _MistakesIndicator(),
              const SizedBox(height: 12),
              const SudokuGrid(),
              const SizedBox(height: 16),
              const GameToolbar(),
              const SizedBox(height: 14),
              const NumberPad(),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}

class _MistakesIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameViewModel>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Erreurs : ',
          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
        ),
        ...List.generate(3, (i) {
          final isMistake = i < vm.mistakes;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isMistake ? Icons.close_rounded : Icons.favorite_rounded,
                key: ValueKey(isMistake),
                color: isMistake ? const Color(0xFFE53935) : const Color(0xFFEF9A9A),
                size: 22,
              ),
            ),
          );
        }),
      ],
    );
  }
}
