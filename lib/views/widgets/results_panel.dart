import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/evaluator_bloc.dart';
import '../../bloc/evaluator_state.dart';
import 'auto_results_view.dart';
import 'manual_results_view.dart';

class ResultsPanel extends StatelessWidget {
  const ResultsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: Colors.black26, width: 2)),
      ),
      child: BlocBuilder<EvaluatorBloc, EvaluatorState>(
        builder: (context, state) {
          if (state.error != null) {
            return _buildErrorView(state.error!);
          }
          if (state.isAutoMode) {
            return AutoResultsView(result: state.autoResult);
          } else {
            return ManualResultsView(result: state.manualResult);
          }
        },
      ),
    );
  }

  Widget _buildErrorView(String error) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ERROR',
            style: TextStyle(
              color: Colors.redAccent,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                error,
                style: GoogleFonts.firaCode(color: Colors.red[200]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
