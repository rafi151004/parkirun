import 'package:get/get.dart';
import 'package:flutter/material.dart'; // Tambahkan ini
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/mqtt_service.dart';

class ParkirController extends GetxController {
  final MqttService _mqttService = MqttService();
  
  var availableSlots = 4.obs;
  var weatherTemp = "--".obs;
  var weatherDesc = "Loading..".obs;
  var historyList = [].obs;
  var announceList = [].obs;
  
  // IP DAN API KEY TETAP SESUAI ASLINYA
  final String baseUrl = "http://192.168.20.18:3000/api";
  final String apiKey = "ee50ee122445ebfcdc41ac646d3ea3c4";

  @override
  void onInit() {
    super.onInit();
    fetchWeather();
    fetchHistory();
    fetchAnnouncements();
  }

  Future<void> fetchWeather() async {
    try {
      final url = "https://api.openweathermap.org/data/2.5/weather?q=Jakarta&appid=$apiKey&units=metric&lang=id";
      final res = await http.get(Uri.parse(url));
      final data = jsonDecode(res.body);
      weatherTemp.value = "${data['main']['temp']}°C";
      weatherDesc.value = data['weather'][0]['description'];
    } catch (e) {
      print("Error Weather: $e");
    }
  }

  // --- READ: AMBIL DATA RIWAYAT ---
  Future<void> fetchHistory() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/history'));
      if (res.statusCode == 200) {
        historyList.assignAll(jsonDecode(res.body));
      }
    } catch(e) {
      print("Error Fetch History: $e");
    }
  }

  // --- READ: AMBIL DATA PENGUMUMAN ---
  Future<void> fetchAnnouncements() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/announcements'));
      if (res.statusCode == 200) {
        announceList.assignAll(jsonDecode(res.body));
      }
    } catch(e) {
      print("Error Fetch Announcements: $e");
    }
  }
  
  // --- CREATE: KIRIM PENGUMUMAN BARU ---
  Future<void> postAnnouncement(String msg) async {
    try {
      final res = await http.post(
          Uri.parse('$baseUrl/announcements'),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"message": msg}),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        fetchAnnouncements();
        Get.snackbar("Sukses", "Pengumuman berhasil dipublikasikan");
      }
    } catch (e) {
      print("Error Post Announcement: $e");
    }
  }

  // --- UPDATE: MENGUBAH PENGUMUMAN YANG SUDAH ADA ---
  Future<void> updateAnnouncement(int id, String newMsg) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/announcements/$id'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"message": newMsg}),
      );
      if (res.statusCode == 200) {
        fetchAnnouncements();
        Get.snackbar("Update Berhasil", "Data perdataan telah diperbarui");
      }
    } catch (e) {
      print("Error Update Announcement: $e");
    }
  }

  // --- DELETE: MENGHAPUS PENGUMUMAN ---
  Future<void> deleteAnnouncement(int id) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/announcements/$id'));
      if (res.statusCode == 200) {
        fetchAnnouncements();
        Get.snackbar("Hapus Berhasil", "Data telah dihapus dari sistem", 
          backgroundColor: const Color(0xFFFF5252), colorText: Colors.white);
      }
    } catch (e) {
      print("Error Delete Announcement: $e");
    }
  }
}