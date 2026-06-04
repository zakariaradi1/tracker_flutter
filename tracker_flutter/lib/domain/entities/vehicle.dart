// lib/domain/entities/vehicle.dart
class Vehicle {
  final String id;
  final String userId;
  final String brand;
  final String model;
  final String licensePlate;
  final int year;
  final DateTime createdAt;

  const Vehicle({
    required this.id,
    required this.userId,
    required this.brand,
    required this.model,
    required this.licensePlate,
    required this.year,
    required this.createdAt,
  });
}
