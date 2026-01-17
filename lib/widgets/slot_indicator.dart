import 'package:flutter/material.dart';

class SlotIndicator extends StatelessWidget {
  final int available;
  final int total;

  const SlotIndicator({required this.available, this.total = 4});

  @override
  Widget build(BuildContext context) {
    bool isFull = available == 0;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isFull ? Colors.red.shade100 : Colors.green.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isFull ? Colors.red : Colors.green, width: 2)
      ),
      child: Column(
        children: [
          Text("SLOT TERSEDIA", style: TextStyle(letterSpacing: 2, color: Colors.black54)),
          SizedBox(height: 10),
          Text("$available", style: TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: Colors.black87)),
          Text("dari $total Slot", style: TextStyle(color: Colors.black54)),
          SizedBox(height: 10),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: isFull ? Colors.red : Colors.green,
              borderRadius: BorderRadius.circular(20)
            ),
            child: Text(isFull ? "PENUH" : "AMAN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }
}