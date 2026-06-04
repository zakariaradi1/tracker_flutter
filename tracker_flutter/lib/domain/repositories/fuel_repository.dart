import '../entities/fuel_entry.dart';

abstract class FuelRepository {
  Stream<List<FuelEntry>> getFuelEntries(String vehicleId);
  Stream<List<FuelEntry>> getAllUserFuelEntries(String userId);
  Future<void> addFuelEntry(FuelEntry entry);
}
