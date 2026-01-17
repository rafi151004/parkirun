import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart'; // Import storage

class AuthController extends GetxController {
  final String baseUrl = "http://192.168.20.18:3000/api";  
  var user = <String, dynamic>{}.obs; 
  final box = GetStorage(); // Inisialisasi storage

  @override
  void onInit() {
    super.onInit();
    // Cek apakah ada data user yang tersimpan di memori browser
    var savedUser = box.read('user_data');
    if (savedUser != null) {
      user.value = Map<String, dynamic>.from(savedUser);
      print("--- SESSION RESTORED: ${user.value['full_name']} ---");
    }
  }

  Future<void> login(String username, String password) async {
    try {
      Get.showOverlay(
        asyncFunction: () async {
          final res = await http.post(
            Uri.parse('$baseUrl/login'),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"username": username, "password": password}),
          ).timeout(const Duration(seconds: 60));

          final data = jsonDecode(res.body);

          if (data['status'] == true) {
            user.value = Map<String, dynamic>.from(data['data']);
            
            // SIMPAN DATA KE STORAGE (Agar tidak hilang saat refresh)
            box.write('user_data', user.value); 
            
            user.refresh();
            update(); 

            Get.snackbar(
              "Sukses", "Selamat Datang, ${user.value['full_name']}",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );

            Get.offAllNamed('/MainWrapper'); 
          } else {
            Get.snackbar("Gagal", data['message'] ?? "Username/Password salah");
          }
        },
        loadingWidget: const Center(child: CircularProgressIndicator()),
      );
    } catch (e) {
      Get.snackbar("Error", "Gagal koneksi server");
      print("ERROR KONEKSI: $e");
    }
  }

  void logout() {
    box.remove('user_data'); // Hapus data dari storage saat logout
    user.value = {};
    user.refresh();
    Get.offAllNamed('/login');
  }
}