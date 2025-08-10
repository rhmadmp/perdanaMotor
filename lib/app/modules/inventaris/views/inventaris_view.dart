import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:perdana_motor/app/modules/cms/models/cms_item_model.dart';
import 'package:perdana_motor/app/modules/inventaris/controllers/inventaris_controller.dart';
import 'package:perdana_motor/app/modules/inventaris/models/inventory_item_model.dart';

class InventarisView extends GetView<InventarisController> {
  const InventarisView({super.key});

  @override
  Widget build(BuildContext context) {
    final InventarisController controller = Get.put(InventarisController());
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),
      body: SafeArea(
        child: Column(
          children: [
            // Custom Header
            _buildHeader(),

            // Search & Filter Section
            _buildSearchAndFilter(),

            // Stats Cards
            _buildStatsCards(controller),

            // Inventory List with Loading State
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return _buildLoadingState();
                } else {
                  return _buildInventoryList(controller);
                }
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6, // Jumlah placeholder items
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Shimmer placeholder untuk title
              Container(
                height: 20,
                width: double.infinity * 0.7,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              // Shimmer placeholder untuk subtitle
              Container(
                height: 16,
                width: double.infinity * 0.5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 12),
              // Shimmer placeholder untuk info row
              Row(
                children: [
                  Container(
                    height: 14,
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    height: 14,
                    width: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4CAF50).withOpacity(0.25),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Inventaris Bengkel',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kelola stok sparepart & tools',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: const Color(0xFFE8F5E8),
                  width: 1,
                ),
              ),
              child: TextField(
                onChanged: (value) {
                  // Trigger search when text changes
                  Get.find<InventarisController>().searchItems(value);
                },
                decoration: InputDecoration(
                  hintText: 'Cari item inventaris...',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Colors.grey.shade400,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => _showFilterDialog(),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.filter_list_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildStatsCards(InventarisController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Obx(() => Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Total Item',
              '${controller.inventoryItems.length}',
              Icons.inventory_outlined,
              const Color(0xFF2E7D32),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildStatCard(
              'Sparepart',
              '${controller.inventoryItems.where((item) => item.purchasePrice > 0).length}',
              Icons.build_outlined,
              const Color(0xFF388E3C),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildStatCard(
              'Service',
              '${controller.inventoryItems.where((item) => item.purchasePrice == 0).length}',
              Icons.handyman_outlined,
              const Color(0xFF43A047),
            ),
          ),
        ],
      )),
    );
  }

  Widget _buildStatCard(String title, String count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: color.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            count,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryList(InventarisController controller) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Obx(() {
        final filteredItems = controller.filteredItems;

        if (filteredItems.isEmpty && controller.inventoryItems.isNotEmpty) {
          return _buildNoResultsState();
        }

        if (controller.inventoryItems.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          itemCount: filteredItems.length,
          itemBuilder: (context, index) {
            final item = filteredItems[index];
            return _buildInventoryCard(item, index);
          },
        );
      }),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 48,
              color: Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Tidak ada hasil ditemukan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2E7D32),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Coba ubah kata kunci atau filter pencarian',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Belum ada item inventaris',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2E7D32),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tambah item pertama untuk memulai',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryCard(InventoryItem item, int index) {
    final isService = item.purchasePrice == 0;
    final profit = item.sellingPrice - item.purchasePrice;
    final profitPercentage = item.purchasePrice > 0
        ? ((profit / item.purchasePrice) * 100).toStringAsFixed(1)
        : '0.0';

    return Dismissible(
      key: Key(item.name + index.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFE53E3E),
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.delete_outline,
              color: Colors.white,
              size: 28,
            ),
            SizedBox(height: 4),
            Text(
              'Hapus',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        _showDeleteConfirmation(item);
        return false;
      },
      child: GestureDetector(
        onLongPress: () => _showItemDialog(item: item),
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
            border: Border.all(
              color: const Color(0xFFE8F5E8),
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isService
                            ? const Color(0xFFF1F8F1)
                            : const Color(0xFFE8F5E8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isService ? Icons.handyman_outlined : Icons.build_outlined,
                        color: isService
                            ? const Color(0xFF43A047)
                            : const Color(0xFF2E7D32),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1B5E20),
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.carType,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isService
                            ? const Color(0xFF43A047).withOpacity(0.1)
                            : const Color(0xFF2E7D32).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isService ? 'SERVICE' : 'PART',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isService
                              ? const Color(0xFF43A047)
                              : const Color(0xFF2E7D32),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Price Information
                Row(
                  children: [
                    if (!isService) ...[
                      Expanded(
                        child: _buildPriceInfo(
                          'Harga Beli',
                          'Rp ${_formatPrice(item.purchasePrice)}',
                          const Color(0xFFFF7043),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: _buildPriceInfo(
                        isService ? 'Tarif Jasa' : 'Harga Jual',
                        'Rp ${_formatPrice(item.sellingPrice)}',
                        const Color(0xFF4CAF50),
                      ),
                    ),
                    if (!isService) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildPriceInfo(
                          'Profit',
                          'Rp ${_formatPrice(profit)}\n($profitPercentage%)',
                          profit >= 0 ? const Color(0xFF4CAF50) : const Color(0xFFE53E3E),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 16),

                // Instruction Text
                // Container(
                //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                //   decoration: BoxDecoration(
                //     color: const Color(0xFFF5F7FA),
                //     borderRadius: BorderRadius.circular(8),
                //     border: Border.all(
                //       color: const Color(0xFFE1E5E9),
                //       width: 1,
                //     ),
                //   ),
                //   child: Row(
                //     children: [
                //       const Icon(
                //         Icons.info_outline,
                //         size: 14,
                //         color: Color(0xFF6B7280),
                //       ),
                //       const SizedBox(width: 8),
                //       Expanded(
                //         child: Text(
                //           'Tahan lama untuk edit • Geser ke kiri untuk hapus',
                //           style: TextStyle(
                //             fontSize: 11,
                //             color: const Color(0xFF6B7280),
                //             fontWeight: FontWeight.w500,
                //           ),
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriceInfo(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color.withOpacity(0.8),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4CAF50).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: FloatingActionButton( // Keep as FloatingActionButton, not extended
        onPressed: () => _showItemDialog(),
        backgroundColor: const Color(0xFF4CAF50),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.add_rounded,
          color: Colors.white,
        )
      ),
    );
  }

  void _showDeleteConfirmation(InventoryItem item) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.delete_outline,
                color: Color(0xFFE53E3E),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Hapus Item',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1B5E20),
              ),
            ),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus "${item.name}"? Tindakan ini tidak dapat dibatalkan.',
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF6B7280),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Batal',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.find<InventarisController>().deleteItem(item.id);
              Get.back();
              Get.snackbar(
                'Berhasil',
                'Item berhasil dihapus',
                backgroundColor: const Color(0xFF4CAF50),
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
                margin: const EdgeInsets.all(16),
                borderRadius: 12,
              );
            },
            child: const Text(
              'Hapus',
              style: TextStyle(
                color: Color(0xFFE53E3E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showItemDialog({InventoryItem? item}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: item?.name);

    final purchasePriceController = TextEditingController(
        text: item?.purchasePrice != null
            ? _formatPriceForEdit(item!.purchasePrice)
            : ''
    );

    final sellingPriceController = TextEditingController(
        text: item?.sellingPrice != null
            ? _formatPriceForEdit(item!.sellingPrice)
            : ''
    );

    // UBAH: Gunakan selectedCarTypeId untuk menyimpan ID TypeCar
    String selectedCarTypeId = '';
    if (item != null) {
      // Cari TypeCar berdasarkan nama yang tersimpan di item
      final matchingCarType = Get.find<InventarisController>()
          .carTypeList
          .firstWhereOrNull((carType) => carType.name == item.carType);
      selectedCarTypeId = matchingCarType?.id ?? '';
    }

    bool isService = item == null ? true : item.purchasePrice == 0; // Default ke service saat tambah baru

    Get.dialog(
      StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    item == null ? Icons.add : Icons.edit,
                    color: const Color(0xFF4CAF50),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  item == null ? 'Tambah Item Baru' : 'Edit Item',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1B5E20),
                  ),
                ),
              ],
            ),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Service Toggle
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F8F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.category_outlined,
                            color: Color(0xFF4CAF50),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'Tipe Item:',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1B5E20),
                            ),
                          ),
                          const Spacer(),
                          Switch.adaptive(
                            value: !isService, // Dibalik logikanya
                            activeColor: const Color(0xFF4CAF50),
                            onChanged: (value) {
                              setState(() {
                                isService = !value; // Dibalik logikanya
                                // if (isService) { // Jika service, harga beli 0
                                //   purchasePriceController.text = '0';
                                // } // Tidak perlu else karena harga beli bisa diisi manual untuk sparepart
                              });
                            },
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isService ? 'Service' : 'Sparepart',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4CAF50),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildTextFormField(
                      controller: nameController,
                      label: 'Nama Item',
                      icon: Icons.inventory_2_outlined,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Nama item tidak boleh kosong';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    if (!isService)
                      _buildTextFormField(
                        controller: purchasePriceController,
                        label: 'Harga Beli',
                        icon: Icons.attach_money_outlined,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Harga beli tidak boleh kosong';
                          }
                          return null;
                        },
                      ),

                    if (!isService) const SizedBox(height: 16),

                    _buildTextFormField(
                      controller: sellingPriceController,
                      label: isService ? 'Tarif Jasa' : 'Harga Jual',
                      icon: Icons.sell_outlined,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '${isService ? 'Tarif jasa' : 'Harga jual'} tidak boleh kosong';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // UBAH: Dropdown untuk memilih TypeCar
                    Obx(() {
                      final controller = Get.find<InventarisController>();

                      if (controller.isLoadingCarTypes.value) {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE8F5E8)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 12),
                              Text('Memuat jenis mobil...'),
                            ],
                          ),
                        );
                      }

                      return DropdownSearch<TypeCar>(
                        items: controller.carTypeList,
                        itemAsString: (TypeCar carType) => carType.name,
                        selectedItem: controller.carTypeList.firstWhereOrNull(
                                (carType) => carType.id == selectedCarTypeId
                        ),
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: 'Jenis Mobil',
                            prefixIcon: const Icon(
                              Icons.directions_car_outlined,
                              color: Color(0xFF4CAF50),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFE8F5E8)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFE8F5E8)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF4CAF50), width: 2),
                            ),
                          ),
                        ),
                        popupProps: PopupProps.menu(
                          menuProps: const MenuProps(
                            backgroundColor: Colors.white,
                          ),
                          showSearchBox: true,
                          searchFieldProps: const TextFieldProps(
                            decoration: InputDecoration(
                              hintText: 'Cari jenis mobil...',
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                          fit: FlexFit.loose,
                          constraints: const BoxConstraints(maxHeight: 300),
                        ),
                        onChanged: (TypeCar? selectedCarType) {
                          setState(() {
                            selectedCarTypeId = selectedCarType?.id ?? '';
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Jenis mobil tidak boleh kosong';
                          }
                          return null;
                        },
                      );
                    }),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text(
                  'Batal',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    // Cari nama TypeCar berdasarkan ID yang dipilih
                    final selectedCarType = Get.find<InventarisController>()
                        .carTypeList
                        .firstWhere((carType) => carType.id == selectedCarTypeId);

                    final newItem = InventoryItem(
                      id: item?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                      name: nameController.text,
                      purchasePrice: isService ? 0 : double.parse(purchasePriceController.text),
                      sellingPrice: double.parse(sellingPriceController.text),
                      carType: selectedCarType.name, // Simpan nama TypeCar
                    );

                    if (item == null) {
                      Get.find<InventarisController>().addItem(newItem);
                      Get.back();
                    } else {
                      Get.find<InventarisController>().updateItem(newItem);
                      Get.back();
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: Text(
                  item == null ? 'Tambah' : 'Perbarui',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatPriceForEdit(double price) {
    // Jika angka adalah bilangan bulat (tidak ada desimal), tampilkan tanpa .0
    if (price == price.roundToDouble()) {
      return price.toInt().toString();
    } else {
      // Jika ada desimal, tampilkan dengan desimal
      return price.toString();
    }
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(
        fontSize: 14,
        color: Color(0xFF1B5E20),
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF4CAF50)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8F5E8)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8F5E8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF4CAF50), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53E3E)),
        ),
        labelStyle: const TextStyle(color: Color(0xFF6B7280)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  String _formatPrice(double price) {
    if (price >= 1000000) {
      return '${(price / 1000000).toStringAsFixed(price % 1000000 == 0 ? 0 : 1)}jt';
    } else if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(price % 1000 == 0 ? 0 : 1)}rb';
    } else {
      return price.toStringAsFixed(0);
    }
  }

  void _showFilterDialog() {
    final controller = Get.find<InventarisController>();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.filter_list_rounded,
                color: Color(0xFF4CAF50),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Filter Item',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1B5E20),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Filter by Category
            const Text(
              'Filter berdasarkan kategori:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 12),
            Obx(() => Column(
              children: [
                _buildFilterOption(
                  'Semua Item',
                  'all',
                  Icons.inventory_2_outlined,
                  controller.selectedFilter.value == 'all',
                      () => controller.setFilter('all'),
                ),
                _buildFilterOption(
                  'Sparepart',
                  'spare_part',
                  Icons.build_outlined,
                  controller.selectedFilter.value == 'spare_part',
                      () => controller.setFilter('spare_part'),
                ),
                _buildFilterOption(
                  'Service',
                  'service',
                  Icons.handyman_outlined,
                  controller.selectedFilter.value == 'service',
                      () => controller.setFilter('service'),
                ),
              ],
            )),

            const SizedBox(height: 20),

            // UBAH: Filter by Car Type menggunakan data dari backend
            const Text(
              'Filter berdasarkan jenis mobil:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              constraints: const BoxConstraints(
                maxHeight: 200, // Batasi tinggi untuk car type filter
              ),
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFFE8F5E8),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Obx(() {
                if (controller.isLoadingCarTypes.value) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      _buildCarTypeFilterOption(
                        'Semua Jenis',
                        '',
                        controller.selectedCarTypeId.value.isEmpty,
                            () => controller.setCarTypeFilter(''),
                      ),
                      ...controller.carTypeList.map((carType) => _buildCarTypeFilterOption(
                        carType.name,
                        carType.id,
                        controller.selectedCarTypeId.value == carType.id,
                            () => controller.setCarTypeFilter(carType.id),
                      )).toList(),
                    ],
                  ),
                );
              }),
            ),

            // Info text jika banyak data
            Obx(() {
              if (controller.carTypeList.length > 5) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Scroll untuk melihat lebih banyak jenis mobil',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.clearFilters();
              Get.back();
            },
            child: const Text(
              'Reset Filter',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Terapkan',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterOption(String title, String value, IconData icon, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4CAF50).withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF4CAF50) : const Color(0xFFE8F5E8),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF4CAF50) : const Color(0xFF6B7280),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? const Color(0xFF4CAF50) : const Color(0xFF1B5E20),
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF4CAF50),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarTypeFilterOption(String title, String value, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4CAF50).withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF4CAF50) : const Color(0xFFE8F5E8),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.directions_car_outlined,
              color: isSelected ? const Color(0xFF4CAF50) : const Color(0xFF6B7280),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? const Color(0xFF4CAF50) : const Color(0xFF1B5E20),
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF4CAF50),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}