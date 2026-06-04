import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/fuel_entry.dart';
import '../../domain/repositories/fuel_repository.dart';
import '../models/fuel_entry_model.dart';

class FirebaseFuelRepository implements FuelRepository {
  final FirebaseFirestore _firestore;

  FirebaseFuelRepository(this._firestore);

  @override
  Stream<List<FuelEntry>> getFuelEntries(String vehicleId) {
    return _firestore
        .collection('fuel_entries')
        .where('vehicleId', isEqualTo: vehicleId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => FuelEntryModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    });
  }

  @override
  Stream<List<FuelEntry>> getAllUserFuelEntries(String userId) {
    return _firestore
        .collection('fuel_entries')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => FuelEntryModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    });
  }

  @override
  Future<void> addFuelEntry(FuelEntry entry) async {
    final model = FuelEntryModel.fromEntity(entry);
    await _firestore.collection('fuel_entries').add(model.toJson());
  }
}
