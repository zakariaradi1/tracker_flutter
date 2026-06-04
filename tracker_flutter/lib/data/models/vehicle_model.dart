import '../../domain/entities/vehicle.dart';

class VehicleModel extends Vehicle {
  const VehicleModel({
    required super.id,
    required super.userId,
    required super.brand,
    required super.model,
    required super.licensePlate,
    required super.year,
    required super.createdAt,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      brand: json['brand'] ?? '',
      model: json['model'] ?? '',
      licensePlate: json['licensePlate'] ?? '',
      year: json['year'] ?? 0,
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'brand': brand,
      'model': model,
      'licensePlate': licensePlate,
      'year': year,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory VehicleModel.fromEntity(Vehicle entity) {
    return VehicleModel(
      id: entity.id,
      userId: entity.userId,
      brand: entity.brand,
      model: entity.model,
      licensePlate: entity.licensePlate,
      year: entity.year,
      createdAt: entity.createdAt,
    );
  }
}
