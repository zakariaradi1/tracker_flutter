// lib/domain/entities/maintenance_category.dart
class MaintenanceCategory {
  final String id;
  final String userId;
  final String name;
  final String? icon;

  const MaintenanceCategory({
    required this.id,
    required this.userId,
    required this.name,
    this.icon,
  });
}

// lib/domain/entities/maintenance.dart
class Maintenance {
  final String id;
  final String vehicleId;
  final String userId;
  final String categoryId;
  final String categoryName;
  final double amount; // MAD
  final String description;
  final DateTime date;

  const Maintenance({
    required this.id,
    required this.vehicleId,
    required this.userId,
    required this.categoryId,
    required this.categoryName,
    required this.amount,
    required this.description,
    required this.date,
  });
}
