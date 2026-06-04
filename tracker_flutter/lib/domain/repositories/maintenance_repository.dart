import '../entities/maintenance.dart';

abstract class MaintenanceRepository {
  Stream<List<Maintenance>> getMaintenanceEntries(String vehicleId);
  Stream<List<Maintenance>> getAllUserMaintenanceEntries(String userId);
  Future<void> addMaintenanceEntry(Maintenance maintenance);
}
