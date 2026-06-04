import '../../domain/entities/maintenance.dart';

class MaintenanceModel extends Maintenance {
  const MaintenanceModel({
    required super.id,
    required super.vehicleId,
    required super.userId,
    required super.categoryId,
    required super.categoryName,
    required super.amount,
    required super.description,
    required super.date,
  });

  factory MaintenanceModel.fromJson(Map<String, dynamic> json) {
    return MaintenanceModel(
      id: json['id'] ?? '',
      vehicleId: json['vehicleId'] ?? '',
      userId: json['userId'] ?? '',
      categoryId: json['categoryId'] ?? '',
      categoryName: json['categoryName'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      description: json['description'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicleId': vehicleId,
      'userId': userId,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'amount': amount,
      'description': description,
      'date': date.toIso8601String(),
    };
  }

  factory MaintenanceModel.fromEntity(Maintenance entity) {
    return MaintenanceModel(
      id: entity.id,
      vehicleId: entity.vehicleId,
      userId: entity.userId,
      categoryId: entity.categoryId,
      categoryName: entity.categoryName,
      amount: entity.amount,
      description: entity.description,
      date: entity.date,
    );
  }
}
