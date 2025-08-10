import 'package:get/get.dart';

import '../modules/cms/bindings/cms_binding.dart';
import '../modules/cms/views/cms_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/inventaris/bindings/inventaris_binding.dart';
import '../modules/inventaris/views/inventaris_view.dart';
import '../modules/rekap/bindings/rekap_binding.dart';
import '../modules/rekap/views/rekap_view.dart';
import '../modules/riwayat/bindings/riwayat_binding.dart';
import '../modules/riwayat/views/riwayat_view.dart';
import '../modules/transaksi/bindings/transaksi_binding.dart';
import '../modules/transaksi/views/transaksi_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.HOME;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.INVENTARIS,
      page: () => const InventarisView(),
      binding: InventarisBinding(),
    ),
    GetPage(
      name: _Paths.TRANSAKSI,
      page: () => const TransaksiView(),
      binding: TransaksiBinding(),
    ),
    GetPage(
      name: _Paths.REKAP,
      page: () => const RekapView(),
      binding: RekapBinding(),
    ),
    GetPage(
      name: _Paths.RIWAYAT,
      page: () => const RiwayatView(),
      binding: RiwayatBinding(),
    ),
    GetPage(
      name: _Paths.CMS,
      page: () => const CmsView(),
      binding: CmsBinding(),
    ),
  ];
}
