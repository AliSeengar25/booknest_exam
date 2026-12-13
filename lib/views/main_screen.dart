import 'package:booknest_exam/constants/app_colors.dart';
import 'package:booknest_exam/controllers/main_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  MainController controller = Get.put(MainController());

  static const Color _borderColor = Color(0xFFE8E6ED);
  static const Color _selectedBgColor = Color(0xFFEFEDFB);

  Widget _navIcon(Widget icon, {bool isSelected = false}) {
    return Container(
      width: 58,
      height: 30,
      alignment: Alignment.center,
      margin: const EdgeInsets.only(bottom: 3),
      decoration: BoxDecoration(
        color: isSelected ? _selectedBgColor : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.backgroundColor,
      body: Obx(
        () => SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: 30, left: 18, right: 18),
            child: controller.screens[controller.screenIndex.value],
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: _borderColor)),
          ),
          child: BottomNavigationBar(
            currentIndex: controller.screenIndex.value,
            backgroundColor: Colors.white,
            elevation: 0,
            iconSize: 22,
            onTap: (value) {
              controller.switchScreens(value);
            },
            selectedLabelStyle: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            selectedItemColor: AppColors.brandPrimary,
            unselectedLabelStyle: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            unselectedItemColor: AppColors.textSecondary,
            items: controller.navItems.map((e) {
              final icon = e['icon'];
              final label = e['label'];
              return BottomNavigationBarItem(
                icon: _navIcon(icon),
                activeIcon: _navIcon(icon, isSelected: true),
                label: label,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
