import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

// Import Controller
import '../../../controllers/auth_controller.dart';
import '../../../controllers/parkir_controller.dart';
import '../../../services/mqtt_service.dart';

// Import Komponen
import 'components/admin_monitoring_card.dart';
import 'components/admin_control_panel.dart';
import 'components/admin_report_chart.dart';
// Import Manager Baru untuk CRUD Announcement
import 'components/admin_announcement_manager.dart'; 

class AdminDashboard extends StatelessWidget {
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
      backgroundColor: const Color(0xFFFFF5F0),
      appBar: AppBar(
        title: const Text(
          "Admin Panel",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          Consumer<MqttService>(
            builder: (context, mqtt, child) {
              bool isConnected = mqtt.status == "Connected";
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(Icons.circle, 
                      size: 10, 
                      color: isConnected ? const Color(0xFF00E676) : Colors.red
                    ),
                    const SizedBox(width: 8),
                    Text(
                      mqtt.status, 
                      style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Color(0xFFFF5252)),
            onPressed: () => auth.logout(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            
            const SizedBox(height: 24),

            const Text(
              "Monitoring Slot (Live)", 
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFFFF7043))
            ),
            const SizedBox(height: 12),
            Consumer<MqttService>(
              builder: (context, mqtt, child) {
                int liveSlot = mqtt.messages.isNotEmpty 
                    ? int.tryParse(mqtt.messages.last) ?? parkir.availableSlots.value 
                    : parkir.availableSlots.value;

                return AdminMonitoringCard(
                  available: liveSlot
                );
              },
            ),

            const SizedBox(height: 24),

            const Text(
              "Kontrol Gate", 
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFFFF7043))
            ),
            const SizedBox(height: 12),
            AdminControlPanel(
              onOpenGate: (type) {
                context.read<MqttService>().publish('parkir/gate', type.toUpperCase()); 
                Get.snackbar(
                  "MQTT Perintah", 
                  "Sinyal $type berhasil dikirim ke perangkat.",
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: const Color(0xFFFF7043),
                  colorText: Colors.white,
                );
              }
            ),

            const SizedBox(height: 24),

            AdminReportChart(),

            const SizedBox(height: 24),

            // MENGGUNAKAN MANAGER BARU (CRUD)
            AdminAnnouncementManager(),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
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
        contentPadding: const EdgeInsets.all(20),
        leading: const CircleAvatar(
          backgroundColor: Colors.white,
          child: Icon(Icons.admin_panel_settings_rounded, color: Color(0xFFFF7043)),
        ),
        title: Text(
          "Halo, ${auth.user.value['full_name'] ?? 'Admin'}", 
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            const Text(
              "Mode Administrator Aktif", 
              style: TextStyle(color: Colors.white70) 
            ),
            const SizedBox(height: 8),
            Text(
              "System Health: Optimal",
              style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 10, fontWeight: FontWeight.bold),
            )
          ],
        ),
      ),
    );
  }
}