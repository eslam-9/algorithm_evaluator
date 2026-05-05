import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/analysis_result.dart';

class AutoChartWidget extends StatelessWidget {
  final AutoAnalysisResult result;
  const AutoChartWidget({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final actualColor = Theme.of(context).colorScheme.primary;
    const fittedColor = Colors.orangeAccent;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          getDrawingHorizontalLine: (v) =>
              const FlLine(color: Colors.white10, strokeWidth: 1),
          getDrawingVerticalLine: (v) =>
              const FlLine(color: Colors.white10, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            axisNameWidget: const Text(
              'Input Size (N)',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, meta) {
                if (v % 200 == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      v.toInt().toString(),
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          leftTitles: AxisTitles(
            axisNameWidget: const Text(
              'Time (ms)',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (v, meta) {
                return Text(
                  v.toStringAsFixed(1),
                  style: const TextStyle(color: Colors.white54, fontSize: 10),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.white24),
        ),
        lineBarsData: [
          if (result.fittedTimesMs.length == result.sizes.length)
            LineChartBarData(
              spots: [
                for (int i = 0; i < result.sizes.length; i++)
                  FlSpot(result.sizes[i], result.fittedTimesMs[i]),
              ],
              isCurved: true,
              color: fittedColor,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              dashArray: [8, 4],
            ),
          LineChartBarData(
            spots: [
              for (int i = 0; i < result.sizes.length; i++)
                FlSpot(result.sizes[i], result.timesMs[i]),
            ],
            isCurved: true,
            color: actualColor,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: actualColor.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }
}
