import 'package:booknest_exam/views/home_screen.dart';
import 'package:booknest_exam/views/profile_screen.dart';
import 'package:booknest_exam/views/saved_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class MainController extends GetxController {
  RxInt screenIndex = 0.obs;

  List<Widget> screens = [
    const HomeScreen(),
    const SavedScreen(),
    const ProfileScreen(),
  ];

  List<Map<String, dynamic>> navItems = [
    {'icon': const Icon(PhosphorIconsBold.house), 'label': 'Home'},
    {'icon': const Icon(PhosphorIconsBold.bookmarkSimple), 'label': 'Saved'},
    {'icon': const Icon(PhosphorIconsBold.user), 'label': 'Profile'},
  ];

  void switchScreens(int index) {
    screenIndex.value = index;
  }
}
