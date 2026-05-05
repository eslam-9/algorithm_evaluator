import 'package:equatable/equatable.dart';
import '../models/analysis_result.dart';

class EvaluatorState extends Equatable {
  final bool isAutoMode;
  final bool isRunning;
  final String? error;
  final AutoAnalysisResult? autoResult;
  final ManualAnalysisResult? manualResult;

  const EvaluatorState({
    this.isAutoMode = true,
    this.isRunning = false,
    this.error,
    this.autoResult,
    this.manualResult,
  });

  EvaluatorState copyWith({
    bool? isAutoMode,
    bool? isRunning,
    String? error,
    AutoAnalysisResult? autoResult,
    ManualAnalysisResult? manualResult,
    bool clearError = false,
  }) {
    return EvaluatorState(
      isAutoMode: isAutoMode ?? this.isAutoMode,
      isRunning: isRunning ?? this.isRunning,
      error: clearError ? null : (error ?? this.error),
      autoResult: autoResult ?? this.autoResult,
      manualResult: manualResult ?? this.manualResult,
    );
  }

  @override
  List<Object?> get props => [
    isAutoMode,
    isRunning,
    error,
    autoResult,
    manualResult,
  ];
}
