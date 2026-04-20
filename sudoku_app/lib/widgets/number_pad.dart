import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/game_viewmodel.dart';

class NumberPad extends StatelessWidget {
  const NumberPad({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(9, (i) => _NumberButton(number: i + 1)),
      ),
    );
  }
}

class _NumberButton extends StatelessWidget {
  final int number;
  const _NumberButton({required this.number});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: AspectRatio(
          aspectRatio: 0.7,
          child: Material(
            color: const Color(0xFF3F51B5),
            borderRadius: BorderRadius.circular(10),
            elevation: 2,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => context.read<GameViewModel>().inputNumber(number),
              child: Center(
                child: Text(
                  '$number',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
