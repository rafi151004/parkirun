import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import 'login_view.dart';

class ProfileScreen extends StatelessWidget {
  final auth = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F0),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column( 
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const CircleAvatar(
                  radius: 60, 
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person_rounded, size: 60, color: Color(0xFFFF7043)),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                auth.user['full_name'] ?? "User", 
                style: const TextStyle(
                  fontSize: 24, 
                  fontWeight: FontWeight.w900, 
                  color: Color(0xFF2D2D2D)
                )
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7043).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "Role: ${auth.user['role'] ?? '-'}",
                  style: const TextStyle(
                    color: Color(0xFFFF7043),
                    fontWeight: FontWeight.bold,
                    fontSize: 14
                  ),
                ),
              ),
              const SizedBox(height: 30),
              // Tambahan informasi Nomor Kendaraan / Plat Nomor
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.directions_car_filled_rounded, color: Color(0xFFFF7043)),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Nomor Kendaraan", style: TextStyle(color: Colors.black38, fontSize: 12)),
                        Text(
                          auth.user['license_plate'] ?? "-", 
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D2D2D))
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: 200,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    auth.logout();
                    Get.offAll(() => LoginScreen());
                  }, 
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF5252),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    "LOGOUT", 
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                  ), 
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "v1.0.0 - Parkirun Mobile",
                style: TextStyle(color: Colors.black26, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}