import 'package:cloud_firestore/cloud_firestore.dart';

class InventoryItem {
  final String id;
  final String name;
  final double purchasePrice;
  final double sellingPrice;
  final String carType;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int quantity; // Optional: untuk stock quantity
  final String? description; // Optional: deskripsi item
  final String? category; // Optional: kategori lebih detail
  final String? supplier; // Optional: nama supplier
  final String? location; // Optional: lokasi penyimpanan

  InventoryItem({
    required this.id,
    required this.name,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.carType,
    this.createdAt,
    this.updatedAt,
    this.quantity = 1,
    this.description,
    this.category,
    this.supplier,
    this.location,
  });

  // Create InventoryItem from Firestore document
  factory InventoryItem.fromFirestore(String id, Map<String, dynamic> data) {
    return InventoryItem(
      id: id,
      name: data['name'] ?? '',
      purchasePrice: (data['purchasePrice'] ?? 0).toDouble(),
      sellingPrice: (data['sellingPrice'] ?? 0).toDouble(),
      carType: data['carType'] ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      quantity: data['quantity'] ?? 1,
      description: data['description'],
      category: data['category'],
      supplier: data['supplier'],
      location: data['location'],
    );
  }

  // Convert InventoryItem to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'carType': carType,
      'quantity': quantity,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (supplier != null) 'supplier': supplier,
      if (location != null) 'location': location,
      // createdAt and updatedAt will be handled separately with FieldValue.serverTimestamp()
    };
  }

  // Create a copy with updated values
  InventoryItem copyWith({
    String? id,
    String? name,
    double? purchasePrice,
    double? sellingPrice,
    String? carType,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? quantity,
    String? description,
    String? category,
    String? supplier,
    String? location,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      carType: carType ?? this.carType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      quantity: quantity ?? this.quantity,
      description: description ?? this.description,
      category: category ?? this.category,
      supplier: supplier ?? this.supplier,
      location: location ?? this.location,
    );
  }

  // Convert to JSON for local storage or API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'carType': carType,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'quantity': quantity,
      'description': description,
      'category': category,
      'supplier': supplier,
      'location': location,
    };
  }

  // Create from JSON
  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      purchasePrice: (json['purchasePrice'] ?? 0).toDouble(),
      sellingPrice: (json['sellingPrice'] ?? 0).toDouble(),
      carType: json['carType'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      quantity: json['quantity'] ?? 1,
      description: json['description'],
      category: json['category'],
      supplier: json['supplier'],
      location: json['location'],
    );
  }

  // Helper methods
  bool get isService => purchasePrice == 0;
  bool get isSparePart => purchasePrice > 0;
  double get profit => sellingPrice - purchasePrice;
  double get profitPercentage => purchasePrice > 0
      ? ((profit / purchasePrice) * 100)
      : 0.0;
  double get totalValue => purchasePrice * quantity;
  bool get isLowStock => quantity <= 5; // Configurable threshold

  // Item type enum for better categorization
  ItemType get type => isService ? ItemType.service : ItemType.sparePart;

  @override
  String toString() {
    return 'InventoryItem(id: $id, name: $name, purchasePrice: $purchasePrice, sellingPrice: $sellingPrice, carType: $carType, quantity: $quantity)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InventoryItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Enum for item types
enum ItemType {
  sparePart,
  service,
}

// Extension for ItemType
extension ItemTypeExtension on ItemType {
  String get displayName {
    switch (this) {
      case ItemType.sparePart:
        return 'Spare Part';
      case ItemType.service:
        return 'Service';
    }
  }

  String get value {
    switch (this) {
      case ItemType.sparePart:
        return 'spare_part';
      case ItemType.service:
        return 'service';
    }
  }
}

// Helper class for inventory statistics
class InventoryStats {
  final int totalItems;
  final int totalSpareParts;
  final int totalServices;
  final double totalInventoryValue;
  final double totalPotentialProfit;
  final int lowStockItems;
  final List<InventoryItem> topProfitableItems;

  InventoryStats({
    required this.totalItems,
    required this.totalSpareParts,
    required this.totalServices,
    required this.totalInventoryValue,
    required this.totalPotentialProfit,
    required this.lowStockItems,
    required this.topProfitableItems,
  });

  factory InventoryStats.calculate(List<InventoryItem> items) {
    final spareParts = items.where((item) => item.isSparePart).toList();
    final services = items.where((item) => item.isService).toList();
    final lowStock = items.where((item) => item.isLowStock).toList();

    final totalValue = spareParts.fold<double>(
        0, (sum, item) => sum + item.totalValue);

    final totalProfit = items.fold<double>(
        0, (sum, item) => sum + item.profit);

    final topProfitable = List<InventoryItem>.from(items)
      ..sort((a, b) => b.profit.compareTo(a.profit))
      ..take(5).toList();

    return InventoryStats(
      totalItems: items.length,
      totalSpareParts: spareParts.length,
      totalServices: services.length,
      totalInventoryValue: totalValue,
      totalPotentialProfit: totalProfit,
      lowStockItems: lowStock.length,
      topProfitableItems: topProfitable,
    );
  }
}