// lib/domain/entities/fuel_entry.dart
class FuelEntry {
  final String id;
  final String vehicleId;
  final String userId;
  final double liters;
  final double amount; // MAD
  final double pricePerLiter;
  final DateTime date;
  final String? notes;

  const FuelEntry({
    required this.id,
    required this.vehicleId,
    required this.userId,
    required this.liters,
    required this.amount,
    required this.pricePerLiter,
    required this.date,
    this.notes,
  });
}
