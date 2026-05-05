import 'package:equatable/equatable.dart';

abstract class EvaluatorEvent extends Equatable {
  const EvaluatorEvent();

  @override
  List<Object?> get props => [];
}

class ToggleModeEvent extends EvaluatorEvent {
  final bool isAutoMode;
  const ToggleModeEvent(this.isAutoMode);

  @override
  List<Object?> get props => [isAutoMode];
}

class RunAnalysisEvent extends EvaluatorEvent {
  final String code;
  final String arrayInput;
  final int maxN;

  const RunAnalysisEvent({
    required this.code,
    required this.arrayInput,
    required this.maxN,
  });

  @override
  List<Object?> get props => [code, arrayInput, maxN];
}
