import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:perdana_motor/app/modules/cms/models/cms_item_model.dart';
import 'package:get/get.dart';

class CmsController extends GetxController with GetSingleTickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Tab Controller
  late TabController tabController;

  // Observable variables
  final isLoading = false.obs;
  final selectedTabIndex = 0.obs;

  // Type Car
  final typeCarList = <TypeCar>[].obs;
  final typeCarNameController = TextEditingController();
  final typeCarDescriptionController = TextEditingController();

  // Mekanik
  final mekanikList = <Mekanik>[].obs;
  final mekanikNameController = TextEditingController();
  final mekanikEmailController = TextEditingController();
  final mekanikPhoneController = TextEditingController();
  final mekanikSpecializationController = TextEditingController();
  final mekanikIsActive = true.obs;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      selectedTabIndex.value = tabController.index;
    });

    loadTypeCars();
    loadMekaniks();
  }

  @override
  void onClose() {
    tabController.dispose();
    typeCarNameController.dispose();
    typeCarDescriptionController.dispose();
    mekanikNameController.dispose();
    mekanikEmailController.dispose();
    mekanikPhoneController.dispose();
    mekanikSpecializationController.dispose();
    super.onClose();
  }

  // TYPE CAR METHODS
  Future<void> loadTypeCars() async {
    try {
      isLoading.value = true;
      final QuerySnapshot snapshot = await _firestore
          .collection('type_cars')
          .orderBy('createdAt', descending: true)
          .get();

      typeCarList.clear();
      for (QueryDocumentSnapshot doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final typeCar = TypeCar.fromFirestore(doc.id, data);
        typeCarList.add(typeCar);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat data type car: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addTypeCar() async {
    if (typeCarNameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Nama type car tidak boleh kosong');
      return;
    }

    try {
      isLoading.value = true;
      final typeCar = TypeCar(
        id: '',
        name: typeCarNameController.text.trim(),
        createdAt: DateTime.now(),
      );

      await _firestore.collection('type_cars').add(typeCar.toFirestore());

      typeCarNameController.clear();
      typeCarDescriptionController.clear();

      await loadTypeCars();
      Get.back();

      Get.snackbar(
        'Berhasil',
        'Type car berhasil ditambahkan',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menambah type car: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateTypeCar(TypeCar typeCar) async {
    if (typeCarNameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Nama type car tidak boleh kosong');
      return;
    }

    try {
      isLoading.value = true;
      final updatedTypeCar = TypeCar(
        id: typeCar.id,
        name: typeCarNameController.text.trim(),
        createdAt: typeCar.createdAt,
      );

      await _firestore
          .collection('type_cars')
          .doc(typeCar.id)
          .update(updatedTypeCar.toFirestore());

      typeCarNameController.clear();
      typeCarDescriptionController.clear();

      await loadTypeCars();
      Get.back();

      Get.snackbar(
        'Berhasil',
        'Type car berhasil diupdate',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengupdate type car: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteTypeCar(String id) async {
    try {
      await _firestore.collection('type_cars').doc(id).delete();
      await loadTypeCars();

      Get.snackbar(
        'Berhasil',
        'Type car berhasil dihapus',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menghapus type car: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // MEKANIK METHODS
  Future<void> loadMekaniks() async {
    try {
      isLoading.value = true;
      final QuerySnapshot snapshot = await _firestore
          .collection('mekaniks')
          .orderBy('createdAt', descending: true)
          .get();

      mekanikList.clear();
      for (QueryDocumentSnapshot doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final mekanik = Mekanik.fromFirestore(doc.id, data);
        mekanikList.add(mekanik);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat data mekanik: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addMekanik() async {
    if (mekanikNameController.text.trim().isEmpty){
      Get.snackbar('Error', 'Nama tidak boleh kosong');
      return;
    }

    try {
      isLoading.value = true;
      final mekanik = Mekanik(
        id: '',
        name: mekanikNameController.text.trim(),
        phone: mekanikPhoneController.text.trim(),
        createdAt: DateTime.now(),
      );

      await _firestore.collection('mekaniks').add(mekanik.toFirestore());

      clearMekanikForm();
      await loadMekaniks();
      Get.back();

      Get.snackbar(
        'Berhasil',
        'Mekanik berhasil ditambahkan',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menambah mekanik: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateMekanik(Mekanik mekanik) async {
    if (mekanikNameController.text.trim().isEmpty ) {
      Get.snackbar('Error', 'Nama tidak boleh kosong');
      return;
    }

    try {
      isLoading.value = true;
      final updatedMekanik = Mekanik(
        id: mekanik.id,
        name: mekanikNameController.text.trim(),
        phone: mekanikPhoneController.text.trim(),
        createdAt: mekanik.createdAt,
      );

      await _firestore
          .collection('mekaniks')
          .doc(mekanik.id)
          .update(updatedMekanik.toFirestore());

      clearMekanikForm();
      await loadMekaniks();
      Get.back();

      Get.snackbar(
        'Berhasil',
        'Mekanik berhasil diupdate',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengupdate mekanik: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteMekanik(String id) async {
    try {
      await _firestore.collection('mekaniks').doc(id).delete();
      await loadMekaniks();

      Get.snackbar(
        'Berhasil',
        'Mekanik berhasil dihapus',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menghapus mekanik: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void clearMekanikForm() {
    mekanikNameController.clear();
    mekanikEmailController.clear();
    mekanikPhoneController.clear();
    mekanikSpecializationController.clear();
    mekanikIsActive.value = true;
  }

  void fillTypeCarForm(TypeCar typeCar) {
    typeCarNameController.text = typeCar.name;
  }

  void fillMekanikForm(Mekanik mekanik) {
    mekanikNameController.text = mekanik.name;
    mekanikPhoneController.text = mekanik.phone;
  }
}