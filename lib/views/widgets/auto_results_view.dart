import 'package:flutter/material.dart';
import '../../models/analysis_result.dart';
import 'auto_chart_widget.dart';

class AutoResultsView extends StatelessWidget {
  final AutoAnalysisResult? result;
  const AutoResultsView({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          color: const Color(0xFF2D2D30),
          child: const Text(
            'ANALYSIS RESULTS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: Colors.white54,
            ),
          ),
        ),
        if (result != null)
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (result!.detectedComplexity.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DETECTED COMPLEXITY',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            result!.detectedComplexity,
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Confidence level: ${result!.confidence}',
                            style: TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Requested max N: ${result!.requestedMaxN} | Tested max N: ${result!.testedMaxN ?? 'N/A'}',
                            style: const TextStyle(color: Colors.white54),
                          ),
                          if (result!.scores.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            const Text(
                              'MODEL SCORES',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (final score in result!.scores)
                              _ScoreBar(
                                scoreName: score.name,
                                percentage: score.percentage,
                                isBest:
                                    score.name == result!.detectedComplexity,
                              ),
                          ],
                        ],
                      ),
                    ),
                  if (result!.sizes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'RUNTIME ACROSS INPUT SIZES',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _LegendDot(
                                color: Theme.of(context).colorScheme.primary,
                                label: 'Measured runtime',
                              ),
                              const _LegendDot(
                                color: Colors.orangeAccent,
                                label: 'Fitted complexity line',
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 280,
                            child: AutoChartWidget(result: result!),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ScoreBar extends StatelessWidget {
  final String scoreName;
  final int percentage;
  final bool isBest;

  const _ScoreBar({
    required this.scoreName,
    required this.percentage,
    required this.isBest,
  });

  @override
  Widget build(BuildContext context) {
    final color = isBest
        ? Theme.of(context).colorScheme.primary
        : Colors.white38;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  scoreName,
                  style: TextStyle(
                    color: isBest ? Colors.white : Colors.white70,
                    fontWeight: isBest ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
              Text(
                '$percentage%',
                style: TextStyle(
                  color: isBest ? Colors.white : Colors.white54,
                  fontWeight: isBest ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              minHeight: 7,
              value: percentage.clamp(0, 100) / 100,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }
}
