import 'package:flutter/material.dart';

class WeatherCard extends StatelessWidget {
  final String temp;
  final String desc;

  const WeatherCard({required this.temp, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(Icons.wb_sunny, size: 40, color: Colors.orange),
        title: Text("Cuaca Hari Ini", style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("$temp, $desc", style: TextStyle(fontSize: 16)),
        trailing: Text("JKT", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
      ),
    );
  }
}