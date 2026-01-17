import 'package:flutter/material.dart';

class AdminControlPanel extends StatelessWidget {
  // Fungsi callback agar logika tetap di Controller, bukan di UI
  final Function(String) onOpenGate; 

  const AdminControlPanel({Key? key, required this.onOpenGate}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Kontrol Darurat (Override)", style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: EdgeInsets.symmetric(vertical: 12)
                ),
                onPressed: () => onOpenGate("OPEN_IN"), 
                icon: Icon(Icons.login),
                label: Text("BUKA GATE IN")
              )
            ),
            SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  padding: EdgeInsets.symmetric(vertical: 12)
                ),
                onPressed: () => onOpenGate("OPEN_OUT"), 
                icon: Icon(Icons.logout),
                label: Text("BUKA GATE OUT")
              )
            ),
          ],
        ),
      ],
    );
  }
}