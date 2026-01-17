import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AdminReportChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Grafik Aktivitas Harian", 
          style: TextStyle(
            fontWeight: FontWeight.w900, 
            color: Color(0xFFFF7043),
            letterSpacing: 1.1
          )
        ),
        const SizedBox(height: 12),
        Container(
          height: 220,
          padding: const EdgeInsets.only(top: 24, bottom: 12, left: 12, right: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true, 
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: Colors.grey.withOpacity(0.1),
                  strokeWidth: 1,
                ),
              ),
              titlesData: const FlTitlesData(show: false), 
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    const FlSpot(0, 1), const FlSpot(1, 4), const FlSpot(2, 2), 
                    const FlSpot(3, 4.5), const FlSpot(4, 3.2), const FlSpot(5, 5)
                  ],
                  isCurved: true,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF8A65), Color(0xFFFF5252)],
                  ),
                  barWidth: 4,
                  isStrokeCapRound: true,
                  // Menggunakan properti dasar FlDotData untuk menghindari error getDotSize
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                      radius: 4,
                      color: Colors.white,
                      strokeWidth: 2,
                      strokeColor: const Color(0xFFFF7043),
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFFFF7043).withOpacity(0.2),
                        const Color(0xFFFF7043).withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  // Menggunakan cara paling stabil untuk warna tooltip
                  getTooltipColor: (touchedSpot) => const Color(0xFF2D2D2D),
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      return LineTooltipItem(
                        'Slot: ${spot.y.toInt()}',
                        const TextStyle(
                          color: Colors.white, 
                          fontWeight: FontWeight.bold
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}