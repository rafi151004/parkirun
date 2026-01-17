import 'dart:io'; // Wajib untuk HttpOverrides
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'views/login_view.dart';
import 'views/main_wrapper.dart';
import 'controllers/auth_controller.dart';
import 'controllers/parkir_controller.dart';
import 'package:get_storage/get_storage.dart';
import 'services/mqtt_service.dart';


void main() async {
  // 1. Inisialisasi binding Flutter
  WidgetsFlutterBinding.ensureInitialized();
  
  
  // 3. Inisialisasi Local Storage
  await GetStorage.init();

  runApp(
    // Membungkus seluruh MyApp dengan MqttService (Provider)
    ChangeNotifierProvider(
      create: (context) => MqttService()..connect(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Parkir Pintar',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      
      // Inisialisasi Controller agar tetap ada di memori (permanent)
      initialBinding: BindingsBuilder(() {
        Get.put(AuthController(), permanent: true);
        Get.put(ParkirController(), permanent: true);
      }),

      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => LoginScreen()),
        GetPage(name: '/MainWrapper', page: () => MainWrapper()),
      ],
    );
  }
}