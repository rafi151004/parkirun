import 'package:flutter/material.dart';

class AdminMonitoringCard extends StatelessWidget {
  final int available;
  final int total;

  const AdminMonitoringCard({
    Key? key, 
    required this.available, 
    this.total = 4
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    int occupied = total - available;

    return Row(
      children: [
        // Card Tersedia (Hijau)
        Expanded(
          child: _buildCard("Tersedia", "$available", Colors.green)
        ),
        SizedBox(width: 12),
        // Card Terisi (Merah)
        Expanded(
          child: _buildCard("Terisi", "$occupied", Colors.red)
        ),
      ],
    );
  }

  Widget _buildCard(String title, String value, Color color) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5))
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(
            fontSize: 32, 
            fontWeight: FontWeight.bold, 
            color: color
          )),
          Text(title, style: TextStyle(
            fontSize: 14, 
            color: Colors.black54
          )),
        ],
      ),
    );
  }
}