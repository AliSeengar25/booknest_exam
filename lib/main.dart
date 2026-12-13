import 'package:booknest_exam/constants/app_pages.dart';
import 'package:booknest_exam/controllers/api_controller.dart';
import 'package:booknest_exam/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(ApiController());
  Get.put(AuthController());
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      getPages: AppPages.routes,
      initialRoute: AppPages.initial,
      home: Scaffold(body: Center(child: Text('Hello World!'))),
    );
  }
}
