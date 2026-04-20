import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/game_viewmodel.dart';

class GameToolbar extends StatelessWidget {
  const GameToolbar({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameViewModel>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ToolButton(
            icon: Icons.undo_rounded,
            label: 'Annuler',
            onTap: vm.canUndo ? vm.undo : null,
          ),
          _ToolButton(
            icon: Icons.backspace_outlined,
            label: 'Effacer',
            onTap: vm.erase,
          ),
          _ToolButton(
            icon: Icons.edit_outlined,
            label: 'Notes',
            onTap: vm.toggleNotesMode,
            active: vm.notesMode,
          ),
          _ToolButton(
            icon: Icons.lightbulb_outline_rounded,
            label: 'Indice (${vm.hintsRemaining})',
            onTap: vm.hintsRemaining > 0 ? vm.useHint : null,
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;

  const _ToolButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    final color = disabled
        ? Colors.grey[350]!
        : active
            ? const Color(0xFF3F51B5)
            : const Color(0xFF424242);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: active
                  ? const Color(0xFFE8EAF6)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
