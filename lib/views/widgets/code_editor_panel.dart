import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/evaluator_bloc.dart';
import '../../bloc/evaluator_state.dart';

class CodeEditorPanel extends StatelessWidget {
  final TextEditingController codeController;
  final TextEditingController arrayController;
  final TextEditingController maxNController;

  const CodeEditorPanel({
    super.key,
    required this.codeController,
    required this.arrayController,
    required this.maxNController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1E1E1E),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            color: const Color(0xFF2D2D30),
            child: const Text(
              'CODE EDITOR Python',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: Colors.white54,
              ),
            ),
          ),
          Expanded(child: _buildCodeEditor()),
          BlocBuilder<EvaluatorBloc, EvaluatorState>(
            builder: (context, state) {
              if (!state.isAutoMode) return _buildManualInput();
              return _buildAutoInput();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCodeEditor() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: codeController,
        maxLines: null,
        expands: true,
        style: GoogleFonts.firaCode(
          fontSize: 14,
          color: const Color(0xFFD4D4D4),
        ),
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: '# Write your algorithm inside a function here...',
          hintStyle: TextStyle(color: Colors.white30),
        ),
      ),
    );
  }

  Widget _buildManualInput() {
    return _buildBottomInput(
      label: 'Array Input:',
      controller: arrayController,
      keyboardType: TextInputType.text,
    );
  }

  Widget _buildAutoInput() {
    return _buildBottomInput(
      label: 'Maximum N:',
      controller: maxNController,
      keyboardType: TextInputType.number,
    );
  }

  Widget _buildBottomInput({
    required String label,
    required TextEditingController controller,
    required TextInputType keyboardType,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF252526),
        border: Border(top: BorderSide(color: Colors.black26)),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: GoogleFonts.firaCode(fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
