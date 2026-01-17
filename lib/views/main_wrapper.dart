import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/parkir_controller.dart';
import 'dashboard_user.dart';
import 'admin/admin_dashboard.dart';
import 'profile_screen.dart';

class MainWrapper extends StatefulWidget {
  @override
  _MainWrapperState createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _idx = 0;
  final auth = Get.find<AuthController>();
  final parkir = Get.put(ParkirController()); 

  @override
  Widget build(BuildContext context) {
    // Kita bungkus dengan Obx agar UI memantau perubahan data di AuthController
    return Obx(() {
      // Pastikan data user sudah ada agar tidak error null
      final String role = auth.user.value['role']?.toString().toLowerCase() ?? 'user';
      bool isAdmin = role == 'admin';
      
      final List<Widget> pages = [
        isAdmin ? AdminDashboard() : UserHomeScreen(),
        ProfileScreen()
      ];

      return Scaffold(
        // Mencegah error jika indeks melampaui jumlah halaman saat transisi role
        body: pages[_idx], 
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _idx,
          onTap: (val) => setState(() => _idx = val),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Beranda"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
          ],
        ),
      );
    });
  }
}