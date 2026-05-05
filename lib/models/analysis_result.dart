class ComplexityScore {
  final String name;
  final double r2;
  final int percentage;

  ComplexityScore({
    required this.name,
    required this.r2,
    required this.percentage,
  });
}

class AutoAnalysisResult {
  final String detectedComplexity;
  final String confidence;
  final List<double> sizes;
  final List<double> timesMs;
  final List<double> fittedTimesMs;
  final List<ComplexityScore> scores;
  final int requestedMaxN;
  final int? testedMaxN;

  AutoAnalysisResult({
    required this.detectedComplexity,
    required this.confidence,
    required this.sizes,
    required this.timesMs,
    required this.fittedTimesMs,
    required this.scores,
    required this.requestedMaxN,
    required this.testedMaxN,
  });
}

class ManualAnalysisResult {
  final String output;
  final String time;

  ManualAnalysisResult({required this.output, required this.time});
}
