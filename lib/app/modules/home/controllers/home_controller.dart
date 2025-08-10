import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:perdana_motor/app/modules/home/views/dashboard_view.dart';
import 'package:perdana_motor/app/modules/inventaris/views/inventaris_view.dart';
import 'package:perdana_motor/app/modules/riwayat/views/riwayat_view.dart';

class HomeController extends GetxController {

  final currentIndex = 0.obs;
  late List<Widget> tabPages;

  @override
  void onInit() {
    super.onInit();
    tabPages = [
      const DashboardView(),
      const RiwayatView(),
      const InventarisView(),
    ];
  }


  void changeTab(int index) {
    currentIndex.value = index;
  }
}