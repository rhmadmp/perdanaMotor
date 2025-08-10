import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:perdana_motor/app/modules/cms/models/cms_item_model.dart';
import 'package:perdana_motor/app/modules/inventaris/models/inventory_item_model.dart';

class InventarisController extends GetxController {
  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'inventory_items';

  // Observable variables
  var inventoryItems = <InventoryItem>[].obs;
  var isLoading = false.obs;
  var searchQuery = ''.obs;
  var selectedFilter = 'all'.obs; // all, spare_part, service

  final carTypeList = <TypeCar>[].obs;
  final selectedCarTypeId = ''.obs;
  final isLoadingCarTypes = false.obs;

  // TAMBAHAN: Stream subscription untuk real-time updates
  late StreamSubscription<QuerySnapshot>? _carTypesSubscription;

  // Filtered items based on search and filter
  List<InventoryItem> get filteredItems {
    List<InventoryItem> items = inventoryItems.toList();

    // Apply search filter (search by name and car type)
    if (searchQuery.value.isNotEmpty) {
      items = items.where((item) =>
      item.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          item.carType.toLowerCase().contains(searchQuery.value.toLowerCase())
      ).toList();
    }

    // Apply category filter
    switch (selectedFilter.value) {
      case 'spare_part':
        items = items.where((item) => item.purchasePrice > 0).toList();
        break;
      case 'service':
        items = items.where((item) => item.purchasePrice == 0).toList();
        break;
      default:
      // Show all items
        break;
    }

    // Apply car type filter menggunakan ID TypeCar
    if (selectedCarTypeId.value.isNotEmpty) {
      // Cari nama TypeCar berdasarkan ID
      final selectedCarType = carTypeList.firstWhereOrNull(
              (carType) => carType.id == selectedCarTypeId.value);

      if (selectedCarType != null) {
        items = items.where((item) =>
        item.carType.toLowerCase() == selectedCarType.name.toLowerCase()
        ).toList();
      }
    }

    return items;
  }

  // Statistics getters
  int get totalItems => inventoryItems.length;
  int get totalSpareParts => inventoryItems.where((item) => item.purchasePrice > 0).length;
  int get totalServices => inventoryItems.where((item) => item.purchasePrice == 0).length;
  double get totalInventoryValue => inventoryItems.fold(0, (sum, item) => sum + (item.purchasePrice * 1)); // Assuming qty = 1 for now

  @override
  void onInit() {
    super.onInit();
    loadInventoryItems();
    // UBAH: Gunakan real-time listener instead of load once
    listenToCarTypesChanges();
  }

  /// Load all inventory items from Firestore
  Future<void> loadInventoryItems() async {
    try {
      isLoading.value = true;

      final QuerySnapshot snapshot = await _firestore
          .collection(_collectionName)
          .orderBy('createdAt', descending: true)
          .get();

      inventoryItems.clear();

      for (QueryDocumentSnapshot doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final item = InventoryItem.fromFirestore(doc.id, data);
        inventoryItems.add(item);
      }

    } catch (e) {
      _handleError('Gagal memuat data inventaris', e);
    } finally {
      isLoading.value = false;
    }
  }

  // METODE LAMA: Load car types sekali (tidak real-time)
  Future<void> loadCarTypesFromBackend() async {
    try {
      isLoadingCarTypes.value = true;
      final QuerySnapshot snapshot = await _firestore
          .collection('type_cars')
          .orderBy('name') // Urutkan berdasarkan nama
          .get();

      carTypeList.clear();
      for (QueryDocumentSnapshot doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final typeCar = TypeCar.fromFirestore(doc.id, data);
        carTypeList.add(typeCar);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat data type car: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoadingCarTypes.value = false;
    }
  }

  /// METODE BARU: Listen to real-time changes for TypeCar
  void listenToCarTypesChanges() {
    try {
      isLoadingCarTypes.value = true;

      _carTypesSubscription = _firestore
          .collection('type_cars')
          .orderBy('name') // Urutkan berdasarkan nama
          .snapshots()
          .listen(
            (QuerySnapshot snapshot) {
          // Update carTypeList dengan data terbaru
          carTypeList.clear();

          for (QueryDocumentSnapshot doc in snapshot.docs) {
            final data = doc.data() as Map<String, dynamic>;
            final typeCar = TypeCar.fromFirestore(doc.id, data);
            carTypeList.add(typeCar);
          }

          // Set loading false setelah data pertama dimuat
          if (isLoadingCarTypes.value) {
            isLoadingCarTypes.value = false;
          }

          print('TypeCar list updated: ${carTypeList.length} items');

          // Optional: Show notification for new additions (only after initial load)
          if (!isLoadingCarTypes.value && carTypeList.isNotEmpty) {
            // Bisa tambahkan logic untuk detect penambahan baru jika diperlukan
          }
        },
        onError: (error) {
          isLoadingCarTypes.value = false;
          _handleError('Gagal memuat data type car', error);
        },
      );

    } catch (e) {
      isLoadingCarTypes.value = false;
      _handleError('Gagal setup listener type car', e);
    }
  }

  /// METODE TAMBAHAN: Manual refresh TypeCar jika diperlukan
  Future<void> refreshCarTypes() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('type_cars')
          .orderBy('name')
          .get();

      carTypeList.clear();
      for (QueryDocumentSnapshot doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final typeCar = TypeCar.fromFirestore(doc.id, data);
        carTypeList.add(typeCar);
      }

      Get.snackbar(
        'Berhasil',
        'Data TypeCar berhasil diperbarui',
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      _handleError('Gagal refresh data type car', e);
    }
  }

  /// Add new inventory item to Firestore
  Future<void> addItem(InventoryItem item) async {
    try {
      isLoading.value = true;

      // Prepare data for Firestore
      final data = item.toFirestore();
      data['createdAt'] = FieldValue.serverTimestamp();
      data['updatedAt'] = FieldValue.serverTimestamp();

      // Add to Firestore
      final DocumentReference docRef = await _firestore
          .collection(_collectionName)
          .add(data);

      // Create item with Firestore ID
      final newItem = item.copyWith(id: docRef.id);

      // Add to local list
      inventoryItems.insert(0, newItem);

      Get.snackbar(
        'Berhasil',
        'Item "${item.name}" berhasil ditambahkan',
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );

    } catch (e) {
      _handleError('Gagal menambahkan item', e);
    } finally {
      isLoading.value = false;
    }
  }

  /// Update existing inventory item in Firestore
  Future<void> updateItem(InventoryItem item) async {
    try {
      isLoading.value = true;

      // Prepare data for Firestore
      final data = item.toFirestore();
      data['updatedAt'] = FieldValue.serverTimestamp();

      // Update in Firestore
      await _firestore
          .collection(_collectionName)
          .doc(item.id)
          .update(data);

      // Update in local list
      final index = inventoryItems.indexWhere((element) => element.id == item.id);
      if (index != -1) {
        inventoryItems[index] = item;
      }

      Get.snackbar(
        'Berhasil',
        'Item "${item.name}" berhasil diperbarui',
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );

    } catch (e) {
      _handleError('Gagal memperbarui item', e);
    } finally {
      isLoading.value = false;
    }
  }

  /// Delete inventory item from Firestore
  Future<void> deleteItem(String id) async {
    try {
      isLoading.value = true;

      // Find item name for feedback
      final item = inventoryItems.firstWhere((item) => item.id == id);
      final itemName = item.name;

      // Delete from Firestore
      await _firestore
          .collection(_collectionName)
          .doc(id)
          .delete();

      // Remove from local list
      inventoryItems.removeWhere((element) => element.id == id);

      Get.snackbar(
        'Berhasil',
        'Item "$itemName" berhasil dihapus',
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );

    } catch (e) {
      _handleError('Gagal menghapus item', e);
    } finally {
      isLoading.value = false;
    }
  }

  /// Delete multiple items (batch delete)
  Future<void> deleteMultipleItems(List<String> ids) async {
    try {
      isLoading.value = true;

      // Create batch
      WriteBatch batch = _firestore.batch();

      // Add delete operations to batch
      for (String id in ids) {
        batch.delete(_firestore.collection(_collectionName).doc(id));
      }

      // Commit batch
      await batch.commit();

      // Remove from local list
      inventoryItems.removeWhere((item) => ids.contains(item.id));

      Get.snackbar(
        'Berhasil',
        '${ids.length} item berhasil dihapus',
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );

    } catch (e) {
      _handleError('Gagal menghapus item', e);
    } finally {
      isLoading.value = false;
    }
  }

  /// Search items
  void searchItems(String query) {
    searchQuery.value = query;
    update();
  }

  /// Filter items by category
  void setFilter(String filter) {
    selectedFilter.value = filter;
    update();
  }

  /// Method untuk car type filter
  void setCarTypeFilter(String carTypeId) {
    selectedCarTypeId.value = carTypeId;
    update();
  }

  List<String> getAllCarTypes() {
    final carTypes = inventoryItems.map((item) => item.carType).toSet().toList();
    carTypes.sort(); // Sort alphabetically
    return carTypes;
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedFilter.value = 'all';
    selectedCarTypeId.value = '';
    update();
  }

  /// Get items by category
  List<InventoryItem> getItemsByCategory(String category) {
    switch (category) {
      case 'spare_part':
        return inventoryItems.where((item) => item.purchasePrice > 0).toList();
      case 'service':
        return inventoryItems.where((item) => item.purchasePrice == 0).toList();
      default:
        return inventoryItems.toList();
    }
  }

  /// Get low stock items (if you add quantity field later)
  List<InventoryItem> getLowStockItems({int threshold = 5}) {
    return [];
  }

  /// Calculate profit for an item
  double calculateProfit(InventoryItem item) {
    return item.sellingPrice - item.purchasePrice;
  }

  /// Calculate profit percentage
  double calculateProfitPercentage(InventoryItem item) {
    if (item.purchasePrice == 0) return 0.0;
    return ((item.sellingPrice - item.purchasePrice) / item.purchasePrice) * 100;
  }

  /// Export inventory data (for reports)
  List<Map<String, dynamic>> exportInventoryData() {
    return inventoryItems.map((item) => {
      'ID': item.id,
      'Nama': item.name,
      'Jenis Mobil': item.carType,
      'Harga Beli': item.purchasePrice,
      'Harga Jual': item.sellingPrice,
      'Profit': calculateProfit(item),
      'Profit %': calculateProfitPercentage(item).toStringAsFixed(2),
      'Tipe': item.purchasePrice == 0 ? 'Service' : 'Spare Part',
    }).toList();
  }

  /// Listen to real-time updates for inventory (optional)
  void listenToInventoryChanges() {
    _firestore
        .collection(_collectionName)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      inventoryItems.clear();

      for (QueryDocumentSnapshot doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final item = InventoryItem.fromFirestore(doc.id, data);
        inventoryItems.add(item);
      }
    });
  }

  /// Handle errors consistently
  void _handleError(String message, dynamic error) {
    print('Inventaris Error: $error');

    String errorMessage = message;
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          errorMessage = '$message: Akses ditolak';
          break;
        case 'unavailable':
          errorMessage = '$message: Layanan tidak tersedia';
          break;
        case 'deadline-exceeded':
          errorMessage = '$message: Koneksi timeout';
          break;
        default:
          errorMessage = '$message: ${error.message}';
      }
    }

    Get.snackbar(
      'Error',
      errorMessage,
      backgroundColor: const Color(0xFFE53E3E),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 4),
    );
  }

  /// Refresh data
  Future<void> refresh() async {
    await loadInventoryItems();
    // Tidak perlu refresh car types karena sudah real-time
  }

  @override
  void onClose() {
    super.onClose();
    // PENTING: Cancel subscription saat controller di dispose
    _carTypesSubscription?.cancel();
  }
}