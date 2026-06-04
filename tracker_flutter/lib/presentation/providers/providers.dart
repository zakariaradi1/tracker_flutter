import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/fuel_entry.dart';
import '../../domain/entities/maintenance.dart';
import '../../data/models/vehicle_model.dart';
import '../../data/models/fuel_maintenance_models.dart';
import '../../data/models/fuel_entry_model.dart';
import '../../data/models/maintenance_model.dart';
import '../../data/repositories/firebase_vehicle_repository.dart';
import '../../data/repositories/firebase_fuel_repository.dart';
import '../../data/repositories/firebase_maintenance_repository.dart';
import '../../domain/repositories/vehicle_repository.dart';
import '../../domain/repositories/fuel_repository.dart';
import '../../domain/repositories/maintenance_repository.dart';

// --- Repositories ---

final firestoreProvider = Provider((ref) => FirebaseFirestore.instance);

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  return FirebaseVehicleRepository(ref.watch(firestoreProvider));
});

final fuelRepositoryProvider = Provider<FuelRepository>((ref) {
  return FirebaseFuelRepository(ref.watch(firestoreProvider));
});

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>((ref) {
  return FirebaseMaintenanceRepository(ref.watch(firestoreProvider));
});

// --- Data Streams ---

final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

final vehiclesProvider = StreamProvider<List<VehicleModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  
  return ref.watch(vehicleRepositoryProvider).getVehicles(user.uid).map(
    (list) => list.map((e) => VehicleModel.fromEntity(e)).toList(),
  );
});

final fuelEntriesProvider = StreamProvider.family<List<FuelEntryModel>, String>((ref, vehicleId) {
  return ref.watch(fuelRepositoryProvider).getFuelEntries(vehicleId).map(
    (list) => list.map((e) => FuelEntryModel.fromEntity(e)).toList(),
  );
});

// --- Dashboard Stats ---

class DashboardStats {
  final double total;
  final double totalFuel;
  final double totalMaintenance;
  final List<FuelEntryModel> fuelEntries;
  final List<MaintenanceModel> maintenanceEntries;

  DashboardStats({
    required this.total,
    required this.totalFuel,
    required this.totalMaintenance,
    required this.fuelEntries,
    required this.maintenanceEntries,
  });

  double get fuelPercent => total > 0 ? (totalFuel / total) * 100 : 0;
  double get maintenancePercent => total > 0 ? (totalMaintenance / total) * 100 : 0;
}

final dashboardStatsProvider = StreamProvider<DashboardStats>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream.value(DashboardStats(
      total: 0,
      totalFuel: 0,
      totalMaintenance: 0,
      fuelEntries: [],
      maintenanceEntries: [],
    ));
  }

  final fuelStream = ref.watch(fuelRepositoryProvider).getAllUserFuelEntries(user.uid);
  final maintenanceStream = ref.watch(maintenanceRepositoryProvider).getAllUserMaintenanceEntries(user.uid);

  return fuelStream.asyncMap((fuels) async {
    final maintenances = await maintenanceStream.first;
    
    final totalFuel = fuels.fold<double>(0, (sum, e) => sum + e.amount);
    final totalMaintenance = maintenances.fold<double>(0, (sum, e) => sum + e.amount);
    
    return DashboardStats(
      total: totalFuel + totalMaintenance,
      totalFuel: totalFuel,
      totalMaintenance: totalMaintenance,
      fuelEntries: fuels.map((e) => FuelEntryModel.fromEntity(e)).toList(),
      maintenanceEntries: maintenances.map((e) => MaintenanceModel.fromEntity(e)).toList(),
    );
  });
});

// --- Actions ---

final fuelActionsProvider = Provider((ref) => FuelActions(ref));
final maintenanceActionsProvider = Provider((ref) => MaintenanceActions(ref));

class FuelActions {
  final Ref _ref;
  FuelActions(this._ref);

  Future<void> add({
    required String vehicleId,
    required double liters,
    required double amount,
    required DateTime date,
    String? notes,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final entry = FuelEntry(
      id: '',
      vehicleId: vehicleId,
      userId: user.uid,
      liters: liters,
      amount: amount,
      pricePerLiter: liters > 0 ? amount / liters : 0,
      date: date,
      notes: notes,
    );

    await _ref.read(fuelRepositoryProvider).addFuelEntry(entry);
  }
}

class MaintenanceActions {
  final Ref _ref;
  MaintenanceActions(this._ref);

  Future<void> add({
    required String vehicleId,
    required String categoryName,
    required double amount,
    required String description,
    required DateTime date,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final maintenance = Maintenance(
      id: '',
      vehicleId: vehicleId,
      userId: user.uid,
      categoryId: 'general',
      categoryName: categoryName,
      amount: amount,
      description: description,
      date: date,
    );

    await _ref.read(maintenanceRepositoryProvider).addMaintenanceEntry(maintenance);
  }
}
