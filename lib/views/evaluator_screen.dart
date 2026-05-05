import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/evaluator_bloc.dart';
import '../bloc/evaluator_event.dart';
import 'widgets/code_editor_panel.dart';
import 'widgets/results_panel.dart';
import 'widgets/evaluator_app_bar.dart';

class EvaluatorScreen extends StatefulWidget {
  const EvaluatorScreen({super.key});

  @override
  State<EvaluatorScreen> createState() => _EvaluatorScreenState();
}

class _EvaluatorScreenState extends State<EvaluatorScreen> {
  final TextEditingController _codeController = TextEditingController(
    text: '''def my_algorithm(arr):
    n = len(arr)
    for i in range(n):
        for j in range(i + 1, n):
            if arr[i] > arr[j]:
                arr[i], arr[j] = arr[j], arr[i]
    return arr''',
  );
  final TextEditingController _arrayController = TextEditingController(
    text: '[9, 8, 7, 6, 5, 4, 3, 2, 1]',
  );
  final TextEditingController _maxNController = TextEditingController(
    text: '100000',
  );

  @override
  void dispose() {
    _codeController.dispose();
    _arrayController.dispose();
    _maxNController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: EvaluatorAppBar(
        onRunPressed: () {
          context.read<EvaluatorBloc>().add(
            RunAnalysisEvent(
              code: _codeController.text,
              arrayInput: _arrayController.text,
              maxN: int.tryParse(_maxNController.text) ?? 640,
            ),
          );
        },
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: CodeEditorPanel(
              codeController: _codeController,
              arrayController: _arrayController,
              maxNController: _maxNController,
            ),
          ),
          const Expanded(flex: 4, child: ResultsPanel()),
        ],
      ),
    );
  }
}
