import 'package:flutter/material.dart';

class AdminAnnouncementForm extends StatefulWidget {
  final Function(String) onSend;

  const AdminAnnouncementForm({Key? key, required this.onSend}) : super(key: key);

  @override
  _AdminAnnouncementFormState createState() => _AdminAnnouncementFormState();
}

class _AdminAnnouncementFormState extends State<AdminAnnouncementForm> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Kirim Pengumuman", style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: "Tulis pesan broadcast...",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 0)
                ),
              )
            ),
            SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(8)),
              child: IconButton(
                icon: Icon(Icons.send, color: Colors.white),
                onPressed: () {
                  if (_controller.text.isNotEmpty) {
                    widget.onSend(_controller.text);
                    _controller.clear();
                    FocusScope.of(context).unfocus(); // Tutup keyboard
                  }
                },
              ),
            )
          ],
        ),
      ],
    );
  }
}