import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/evaluator_service.dart';
import '../models/analysis_result.dart';
import 'evaluator_event.dart';
import 'evaluator_state.dart';

class EvaluatorBloc extends Bloc<EvaluatorEvent, EvaluatorState> {
  final EvaluatorService _service;

  EvaluatorBloc(this._service) : super(const EvaluatorState()) {
    on<ToggleModeEvent>(_onToggleMode);
    on<RunAnalysisEvent>(_onRunAnalysis);
  }

  void _onToggleMode(ToggleModeEvent event, Emitter<EvaluatorState> emit) {
    emit(state.copyWith(isAutoMode: event.isAutoMode));
  }

  Future<void> _onRunAnalysis(
    RunAnalysisEvent event,
    Emitter<EvaluatorState> emit,
  ) async {
    emit(state.copyWith(isRunning: true, clearError: true));
    try {
      final result = await _service.runPythonScript(
        state.isAutoMode,
        event.code,
        event.arrayInput,
        event.maxN,
      );
      if (result.containsKey('error')) {
        emit(state.copyWith(error: result['error'], isRunning: false));
        return;
      }
      if (state.isAutoMode) {
        final autoRes = AutoAnalysisResult(
          detectedComplexity: result['complexity'] ?? 'Unknown',
          confidence: result['confidence'] ?? 'Unknown',
          sizes: List<double>.from(result['sizes'].map((x) => x.toDouble())),
          timesMs: List<double>.from(
            result['times_ms'].map((x) => x.toDouble()),
          ),
          fittedTimesMs: List<double>.from(
            (result['fitted_times_ms'] ?? []).map((x) => x.toDouble()),
          ),
          scores: List<ComplexityScore>.from(
            (result['scores'] ?? []).map(
              (score) => ComplexityScore(
                name: score['name'] ?? '',
                r2: (score['r2'] ?? 0).toDouble(),
                percentage: score['percentage'] ?? 0,
              ),
            ),
          ),
          requestedMaxN: result['requested_max_n'] ?? event.maxN,
          testedMaxN: result['tested_max_n'],
        );
        emit(state.copyWith(autoResult: autoRes, isRunning: false));
      } else {
        final manualRes = ManualAnalysisResult(
          output: result['output'] ?? '',
          time: '${result['time_ms'].toStringAsFixed(4)} ms',
        );
        emit(state.copyWith(manualResult: manualRes, isRunning: false));
      }
    } catch (e) {
      emit(state.copyWith(error: e.toString(), isRunning: false));
    }
  }
}
