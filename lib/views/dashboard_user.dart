import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/parkir_controller.dart';
import '../services/mqtt_service.dart';
import '../widgets/weather_card.dart';

class UserHomeScreen extends StatelessWidget {
  final parkir = Get.find<ParkirController>();
  final auth = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final mqttService = context.read<MqttService>();
      if (mqttService.status == "Disconnected") {
        mqttService.connect();
      }
    });

    return Scaffold(
      // Latar belakang krem lembut khas senja
      backgroundColor: const Color(0xFFFFF5F0),
      appBar: AppBar(
        title: const Text(
          "Parkir Pintar - User",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        elevation: 0,
        // Gradasi AppBar ke warna Sunset
        backgroundColor: const Color(0xFFFF7043),
        actions: [
          Consumer<MqttService>(
            builder: (context, mqtt, child) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Icon(
                  Icons.circle,
                  size: 14,
                  // Hijau neon untuk kontras koneksi
                  color: mqtt.status == "Connected" ? const Color(0xFF00E676) : Colors.redAccent,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => auth.logout(),
          )
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xFFFF7043),
        onRefresh: () async {
          await parkir.fetchWeather();
          await parkir.fetchHistory();
          await parkir.fetchAnnouncements();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // CARD SELAMAT DATANG DENGAN GRADASI SUNSET
            Obx(() {
              final String namaTuan = auth.user.value['full_name']?.toString() ?? 'User';
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF8A65), Color(0xFFFF5252)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF5252).withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  title: Text(
                    "Halo, $namaTuan",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)
                  ),
                  subtitle: const Text(
                    "Cek ketersediaan parkir Anda hari ini.",
                    style: TextStyle(color: Colors.white70)
                  ),
                  trailing: const Icon(Icons.wb_twilight_rounded, color: Colors.white, size: 35),
                ),
              );
            }),
            const SizedBox(height: 16),
            
            // WEATHER CARD (Tetap menggunakan widget internal Tuan)
            Obx(() => WeatherCard(
              temp: parkir.weatherTemp.value, 
              desc: parkir.weatherDesc.value
            )),
            
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: Consumer<MqttService>(
                    builder: (context, mqtt, child) {
                      String liveSlot = mqtt.messages.isNotEmpty 
                          ? mqtt.messages.last 
                          : parkir.availableSlots.value.toString();

                      return _buildShortcutCard(
                        title: "Slot Kosong",
                        icon: Icons.local_parking_rounded,
                        color: const Color(0xFF43A047), // Hijau yang lebih teduh
                        value: liveSlot, 
                        onTap: () => _showSlotDetail(liveSlot),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => _buildShortcutCard(
                    title: "Riwayat Anda",
                    icon: Icons.history_rounded,
                    color: const Color(0xFFFF7043), // Oranye Sunset
                    value: parkir.historyList.length.toString(),
                    onTap: () => _showHistoryBottomSheet(),
                  )),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            const Text(
              "PENGUMUMAN", 
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFFFF7043), letterSpacing: 1.2)
            ),
            const SizedBox(height: 10),
            Obx(() => parkir.announceList.isEmpty 
              ? const Center(child: Text("Belum ada pengumuman.", style: TextStyle(color: Colors.grey))) 
              : Column(
                  children: parkir.announceList.map((e) => Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    color: Colors.white,
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFFFF5F0),
                        child: Icon(Icons.campaign_rounded, color: Color(0xFFFF7043)),
                      ),
                      title: Text(e['message'] ?? "", style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(e['created_at'] ?? "", style: const TextStyle(fontSize: 12)),
                    ),
                  )).toList(),
                )
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShortcutCard({
    required String title, required IconData icon, required Color color, 
    required String value, required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 16),
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: color)),
            Text(title, style: TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  void _showSlotDetail(String currentSlot) {
    Get.defaultDialog(
      title: "Status Parkir",
      titleStyle: const TextStyle(fontWeight: FontWeight.bold),
      middleText: "Saat ini tersedia $currentSlot slot kosong.",
      textConfirm: "Oke",
      buttonColor: const Color(0xFFFF7043),
      confirmTextColor: Colors.white,
      radius: 15,
      onConfirm: () => Get.back(),
    );
  }

  void _showHistoryBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.vertical(top: Radius.circular(25))
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 20),
            const Text("Riwayat Terakhir", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const Divider(height: 30),
            Flexible(
              child: Obx(() => ListView.builder(
                shrinkWrap: true,
                itemCount: parkir.historyList.length,
                itemBuilder: (context, index) {
                  var item = parkir.historyList[index];
                  bool isMasuk = item['type'] == 'MASUK';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBFBFB),
                      borderRadius: BorderRadius.circular(12)
                    ),
                    child: ListTile(
                      leading: Icon(
                        isMasuk ? Icons.arrow_circle_down_rounded : Icons.arrow_circle_up_rounded,
                        color: isMasuk ? const Color(0xFF43A047) : const Color(0xFFFF7043),
                        size: 30,
                      ),
                      title: Text("Kendaraan ${item['type']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${item['created_at']}", style: const TextStyle(fontSize: 12)),
                    ),
                  );
                },
              )),
            ),
          ],
        ),
      ),
    );
  }
}