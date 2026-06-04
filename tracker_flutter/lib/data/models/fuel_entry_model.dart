import '../../domain/entities/fuel_entry.dart';

class FuelEntryModel extends FuelEntry {
  const FuelEntryModel({
    required super.id,
    required super.vehicleId,
    required super.userId,
    required super.liters,
    required super.amount,
    required super.pricePerLiter,
    required super.date,
    super.notes,
  });

  factory FuelEntryModel.fromJson(Map<String, dynamic> json) {
    return FuelEntryModel(
      id: json['id'] ?? '',
      vehicleId: json['vehicleId'] ?? '',
      userId: json['userId'] ?? '',
      liters: (json['liters'] ?? 0).toDouble(),
      amount: (json['amount'] ?? 0).toDouble(),
      pricePerLiter: (json['pricePerLiter'] ?? 0).toDouble(),
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicleId': vehicleId,
      'userId': userId,
      'liters': liters,
      'amount': amount,
      'pricePerLiter': pricePerLiter,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory FuelEntryModel.fromEntity(FuelEntry entity) {
    return FuelEntryModel(
      id: entity.id,
      vehicleId: entity.vehicleId,
      userId: entity.userId,
      liters: entity.liters,
      amount: entity.amount,
      pricePerLiter: entity.pricePerLiter,
      date: entity.date,
      notes: entity.notes,
    );
  }
}
