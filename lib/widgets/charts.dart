// Modül 1 — Varlık, Borç ve Raporlama | Melike Çağıran
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';

/// fl_chart üzerine, projenin renkleriyle yazılmış sarmalayıcılar.
class DonutChart extends StatelessWidget {
  final Map<String, double> data;
  final List<Color> colors;
  final String centerLabel;
  final String centerValue;
  const DonutChart({
    super.key,
    required this.data,
    required this.colors,
    required this.centerLabel,
    required this.centerValue,
  });

  @override
  Widget build(BuildContext context) {
    final total = data.values.fold(0.0, (a, b) => a + b);
    final entries = data.entries.toList();
    return RepaintBoundary(
      child: SizedBox(
        height: 190,
        child: Stack(alignment: Alignment.center, children: [
          PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 58,
              startDegreeOffset: -90,
              sections: [
                for (var i = 0; i < entries.length; i++)
                  PieChartSectionData(
                    value: entries[i].value,
                    color: colors[i % colors.length],
                    radius: 24,
                    showTitle: false,
                  ),
              ],
            ),
          ),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text(centerLabel,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 2),
            Text(centerValue,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            if (total > 0)
              Text('${entries.length} kalem',
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 11)),
          ]),
        ]),
      ),
    );
  }
}

class ChartLegend extends StatelessWidget {
  final Map<String, double> data;
  final List<Color> colors;
  const ChartLegend({super.key, required this.data, required this.colors});

  @override
  Widget build(BuildContext context) {
    final total = data.values.fold(0.0, (a, b) => a + b);
    final entries = data.entries.toList();
    return Column(
      children: [
        for (var i = 0; i < entries.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                    color: colors[i % colors.length],
                    borderRadius: BorderRadius.circular(3)),
              ),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(entries[i].key,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textSecondary))),
              Text(Fmt.money(entries[i].value),
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              SizedBox(
                width: 42,
                child: Text(
                  total == 0
                      ? '-'
                      : '${(entries[i].value / total * 100).toStringAsFixed(0)}%',
                  textAlign: TextAlign.right,
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ),
            ]),
          ),
      ],
    );
  }
}

class TrendLineChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final Color color;
  final double height;
  final Color? labelColor;
  final Color? gridColor;
  const TrendLineChart({
    super.key,
    required this.values,
    required this.labels,
    this.color = AppColors.primary,
    this.height = 180,
    this.labelColor,
    this.gridColor,
  });

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return SizedBox(height: height);
    final minV = values.reduce((a, b) => a < b ? a : b);
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final pad = (maxV - minV) == 0 ? maxV * 0.1 + 1 : (maxV - minV) * 0.25;
    final lblColor = labelColor ?? AppColors.textMuted;
    final grdColor = gridColor ?? AppColors.border;
    return RepaintBoundary(
      child: SizedBox(
        height: height,
        child: LineChart(
          LineChartData(
            minY: minV - pad,
            maxY: maxV + pad,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: (maxV - minV + 2 * pad) / 3,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: grdColor, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 46,
                  minIncluded: false,
                  maxIncluded: false,
                  interval: (maxV - minV + 2 * pad) / 3,
                  getTitlesWidget: (v, _) => Text(Fmt.compact(v),
                      style: TextStyle(color: lblColor, fontSize: 10)),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 26,
                  interval: 1,
                  getTitlesWidget: (v, _) {
                    final i = v.toInt();
                    if (i < 0 || i >= labels.length) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(labels[i],
                          style: TextStyle(color: lblColor, fontSize: 11)),
                    );
                  },
                ),
              ),
            ),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => AppColors.surfaceAlt,
                getTooltipItems: (spots) => spots
                    .map((s) => LineTooltipItem(
                        Fmt.money(s.y),
                        const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700)))
                    .toList(),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: [
                  for (var i = 0; i < values.length; i++)
                    FlSpot(i.toDouble(), values[i]),
                ],
                isCurved: true,
                curveSmoothness: 0.3,
                color: color,
                barWidth: 3,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (s, p, b, i) => FlDotCirclePainter(
                      radius: 3.5,
                      color: color,
                      strokeWidth: 2,
                      strokeColor: AppColors.background),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      color.withValues(alpha: 0.28),
                      color.withValues(alpha: 0.0)
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class IncomeExpenseBarChart extends StatelessWidget {
  final List<double> income;
  final List<double> expense;
  final List<String> labels;
  const IncomeExpenseBarChart({
    super.key,
    required this.income,
    required this.expense,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    final maxV = [...income, ...expense].reduce((a, b) => a > b ? a : b);
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          maxY: maxV * 1.2,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxV / 2,
            getDrawingHorizontalLine: (_) =>
                const FlLine(color: AppColors.border, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                minIncluded: false,
                maxIncluded: false,
                interval: maxV / 2,
                getTitlesWidget: (v, _) => Text(Fmt.compact(v),
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 10)),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: 1,
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i < 0 || i >= labels.length) {
                    return const SizedBox.shrink();
                  }
                  return Text(labels[i],
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 11));
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppColors.surfaceAlt,
            ),
          ),
          barGroups: [
            for (var i = 0; i < labels.length; i++)
              BarChartGroupData(x: i, barsSpace: 4, barRods: [
                BarChartRodData(
                    toY: income[i],
                    color: AppColors.primary,
                    width: 9,
                    borderRadius: BorderRadius.circular(4)),
                BarChartRodData(
                    toY: expense[i],
                    color: AppColors.danger,
                    width: 9,
                    borderRadius: BorderRadius.circular(4)),
              ]),
          ],
        ),
      ),
    );
  }
}

class MiniSparkline extends StatelessWidget {
  final List<double> values;
  final Color color;
  const MiniSparkline({super.key, required this.values, required this.color});

  @override
  Widget build(BuildContext context) {
    final minV = values.reduce((a, b) => a < b ? a : b);
    final maxV = values.reduce((a, b) => a > b ? a : b);
    return LineChart(
      LineChartData(
        minY: minV - (maxV - minV) * 0.2 - 1,
        maxY: maxV + (maxV - minV) * 0.2 + 1,
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < values.length; i++)
                FlSpot(i.toDouble(), values[i])
            ],
            isCurved: true,
            color: color,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 0.15),
            ),
          ),
        ],
      ),
    );
  }
}
