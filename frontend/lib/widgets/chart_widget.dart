import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';

class FailurePieChart extends StatelessWidget {
  final List<dynamic> distributionData;

  const FailurePieChart({
    Key? key,
    required this.distributionData,
  }) : super(key: key);

  // Mapped colors for failure types
  Color _getColorForFailure(String failureType) {
    switch (failureType) {
      case 'No Failure':
        return const Color(0xFF10B981); // Emerald Green
      case 'Power Failure':
        return const Color(0xFFFBBF24); // Amber Yellow
      case 'Tool Wear Failure':
        return const Color(0xFFF87171); // Soft Red
      case 'Overstrain Failure':
        return const Color(0xFF818CF8); // Indigo Blue
      case 'Heat Dissipation Failure':
        return const Color(0xFFF472B6); // Pink
      case 'Random Failures':
        return const Color(0xFFA78BFA); // Violet Purple
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Filter out No Failure if desired, or keep it. Let's keep it but color it beautifully
    final validData = distributionData.where((d) => (d['count'] as num) > 0).toList();

    if (validData.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: Text(
          'Tidak ada data hasil prediksi',
          style: GoogleFonts.outfit(
            color: isDark ? Colors.white54 : Colors.black45,
            fontSize: 14.0,
          ),
        ),
      );
    }

    final total = validData.map((d) => d['count'] as int).reduce((a, b) => a + b);

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 40,
              sections: validData.map((d) {
                final count = d['count'] as int;
                final percentage = (count / total * 100).toStringAsFixed(1);
                return PieChartSectionData(
                  color: _getColorForFailure(d['failure_type']),
                  value: count.toDouble(),
                  title: '$percentage%',
                  radius: 50,
                  titleStyle: GoogleFonts.outfit(
                    fontSize: 12.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16.0),
        Wrap(
          spacing: 12.0,
          runSpacing: 8.0,
          alignment: WrapAlignment.center,
          children: validData.map((d) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _getColorForFailure(d['failure_type']),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6.0),
                Text(
                  '${d['failure_type']} (${d['count']})',
                  style: GoogleFonts.outfit(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}

class PredictionLineChart extends StatelessWidget {
  final List<dynamic> dailyData;

  const PredictionLineChart({
    Key? key,
    required this.dailyData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (dailyData.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: Text(
          'Tidak ada data harian',
          style: GoogleFonts.outfit(
            color: isDark ? Colors.white54 : Colors.black45,
            fontSize: 14.0,
          ),
        ),
      );
    }

    // reverse list if it's stored ascending or descending
    final chartData = dailyData.toList();

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: isDark ? Colors.white12 : Colors.black12,
              strokeWidth: 1.0,
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1.0,
                getTitlesWidget: (value, meta) {
                  final int index = value.toInt();
                  if (index >= 0 && index < chartData.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        chartData[index]['date'],
                        style: GoogleFonts.outfit(
                          color: isDark ? Colors.white54 : Colors.black54,
                          fontSize: 10.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 35,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: GoogleFonts.outfit(
                      color: isDark ? Colors.white54 : Colors.black54,
                      fontSize: 10.0,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (chartData.length - 1).toDouble(),
          minY: 0,
          lineBarsData: [
            // Line for total predictions
            LineChartBarData(
              spots: chartData.asMap().entries.map((entry) {
                final idx = entry.key;
                final val = entry.value['count'] as int;
                return FlSpot(idx.toDouble(), val.toDouble());
              }).toList(),
              isCurved: true,
              color: const Color(0xFF2575FC),
              barWidth: 3.5,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                  radius: 4.0,
                  color: Colors.white,
                  strokeWidth: 2.0,
                  strokeColor: const Color(0xFF2575FC),
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: const Color(0xFF2575FC).withOpacity(0.12),
              ),
            ),
            // Line for failures count
            LineChartBarData(
              spots: chartData.asMap().entries.map((entry) {
                final idx = entry.key;
                final val = entry.value['failures'] as int;
                return FlSpot(idx.toDouble(), val.toDouble());
              }).toList(),
              isCurved: true,
              color: const Color(0xFFF87171),
              barWidth: 3.0,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                  radius: 3.0,
                  color: Colors.white,
                  strokeWidth: 2.0,
                  strokeColor: const Color(0xFFF87171),
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: const Color(0xFFF87171).withOpacity(0.08),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
