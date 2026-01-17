import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/parkir_controller.dart';

class AdminAnnouncementManager extends StatelessWidget {
  final parkir = Get.find<ParkirController>();
  final TextEditingController _msgC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Manajemen Pengumuman (CRUD)",
          style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFFF7043), letterSpacing: 1.1)
        ),
        const SizedBox(height: 12),
        // CREATE: Form Input untuk menambah data baru
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
          ),
          child: Column(
            children: [
              TextField(
                controller: _msgC,
                decoration: InputDecoration(
                  hintText: "Tulis pengumuman baru...",
                  filled: true,
                  fillColor: const Color(0xFFFFF5F0),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_msgC.text.isNotEmpty) {
                      parkir.postAnnouncement(_msgC.text); // Fungsi Create
                      _msgC.clear();
                    }
                  },
                  icon: const Icon(Icons.send_rounded),
                  label: const Text("PUBLIKASIKAN"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7043),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // READ, UPDATE, DELETE: Menampilkan daftar data
        Obx(() => ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: parkir.announceList.length,
          itemBuilder: (context, index) {
            var data = parkir.announceList[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                title: Text(data['message'] ?? "", style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(data['created_at'] ?? ""),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // UPDATE: Tombol Edit (Opsional)
                    IconButton(
                      icon: const Icon(Icons.edit_note_rounded, color: Colors.orange),
                      onPressed: () => _showEditDialog(data['id'], data['message']),
                    ),
                    // DELETE: Tombol Hapus data
                    IconButton(
                      icon: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
                      onPressed: () => parkir.deleteAnnouncement(data['id']), // Fungsi Delete
                    ),
                  ],
                ),
              ),
            );
          },
        )),
      ],
    );
  }

  // Dialog untuk Update Data
  void _showEditDialog(int id, String oldMsg) {
    TextEditingController _editC = TextEditingController(text: oldMsg);
    Get.defaultDialog(
      title: "Edit Pengumuman",
      backgroundColor: const Color(0xFFFFF5F0),
      content: TextField(controller: _editC),
      textConfirm: "Simpan",
      confirmTextColor: Colors.white,
      buttonColor: const Color(0xFFFF7043),
      onConfirm: () {
        parkir.updateAnnouncement(id, _editC.text); // Fungsi Update
        Get.back();
      }
    );
  }
}