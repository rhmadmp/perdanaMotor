import 'package:cloud_firestore/cloud_firestore.dart';

// Models
class TypeCar {
  final String id;
  final String name;
  final DateTime createdAt;

  TypeCar({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  factory TypeCar.fromFirestore(String id, Map<String, dynamic> data) {
    return TypeCar(
      id: id,
      name: data['name'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class Mekanik {
  final String id;
  final String name;
  final String phone;
  final DateTime createdAt;

  Mekanik({
    required this.id,
    required this.name,
    required this.phone,
    required this.createdAt,
  });

  factory Mekanik.fromFirestore(String id, Map<String, dynamic> data) {
    return Mekanik(
      id: id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'phone': phone,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}