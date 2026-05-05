import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/evaluator_bloc.dart';
import '../../bloc/evaluator_event.dart';
import '../../bloc/evaluator_state.dart';

class EvaluatorAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onRunPressed;
  const EvaluatorAppBar({super.key, required this.onRunPressed});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        children: [
          const Text('Algorithm ', style: TextStyle(color: Colors.white70)),
          Text(
            'Performance Evaluator',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      backgroundColor: const Color(0xFF2D2D30),
      elevation: 4,
      actions: [
        _buildToggleModes(context),
        const SizedBox(width: 16),
        _buildRunButton(context),
      ],
    );
  }

  Widget _buildToggleModes(BuildContext context) {
    return BlocBuilder<EvaluatorBloc, EvaluatorState>(
      builder: (context, state) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ModeButton(
                title: 'Manual',
                isSelected: !state.isAutoMode,
                isLeft: true,
                onTap: () => context.read<EvaluatorBloc>().add(
                  const ToggleModeEvent(false),
                ),
              ),
              _ModeButton(
                title: 'Auto',
                isSelected: state.isAutoMode,
                isLeft: false,
                onTap: () => context.read<EvaluatorBloc>().add(
                  const ToggleModeEvent(true),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRunButton(BuildContext context) {
    return BlocBuilder<EvaluatorBloc, EvaluatorState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
          child: ElevatedButton.icon(
            onPressed: state.isRunning ? null : onRunPressed,
            icon: state.isRunning
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.play_arrow),
            label: const Text(
              'Run Analysis',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.black87,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isLeft;
  const _ModeButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
    required this.isLeft,
  });

  @override
  Widget build(BuildContext context) {
    final radius = isLeft
        ? const BorderRadius.only(
            topLeft: Radius.circular(8),
            bottomLeft: Radius.circular(8),
          )
        : const BorderRadius.only(
            topRight: Radius.circular(8),
            bottomRight: Radius.circular(8),
          );
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white12 : Colors.transparent,
          borderRadius: radius,
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white54,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
