import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/maintenance.dart';
import '../../domain/repositories/maintenance_repository.dart';
import '../models/maintenance_model.dart';

class FirebaseMaintenanceRepository implements MaintenanceRepository {
  final FirebaseFirestore _firestore;

  FirebaseMaintenanceRepository(this._firestore);

  @override
  Stream<List<Maintenance>> getMaintenanceEntries(String vehicleId) {
    return _firestore
        .collection('maintenance_entries')
        .where('vehicleId', isEqualTo: vehicleId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MaintenanceModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    });
  }

  @override
  Stream<List<Maintenance>> getAllUserMaintenanceEntries(String userId) {
    return _firestore
        .collection('maintenance_entries')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MaintenanceModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    });
  }

  @override
  Future<void> addMaintenanceEntry(Maintenance maintenance) async {
    final model = MaintenanceModel.fromEntity(maintenance);
    await _firestore.collection('maintenance_entries').add(model.toJson());
  }
}
