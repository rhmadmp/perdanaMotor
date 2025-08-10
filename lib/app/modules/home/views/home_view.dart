import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:perdana_motor/app/modules/home/controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() => controller.tabPages[controller.currentIndex.value]),
      bottomNavigationBar: Obx(() => BottomNavigationBar(
        selectedItemColor: Color(0xFF388E3C),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        currentIndex: controller.currentIndex.value,
        onTap: controller.changeTab,
        items: const [
          BottomNavigationBarItem(
            label: 'Utama',
            icon: Icon(Icons.home),
            activeIcon: Icon(Icons.home, color: Color(0xFF388E3C)),
          ),
          BottomNavigationBarItem(
            label: 'Riwayat',
            icon: Icon(Icons.history),
            activeIcon: Icon(Icons.history, color: Color(0xFF388E3C)),
          ),
          BottomNavigationBarItem(
            label: 'Inventaris',
            icon: Icon(Icons.inventory_sharp),
            activeIcon: Icon(Icons.inventory_sharp, color: Color(0xFF388E3C)),
          )
        ],
      )),
    );
  }
}