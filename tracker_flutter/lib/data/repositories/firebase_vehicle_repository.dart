import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';
import '../models/vehicle_model.dart';

class FirebaseVehicleRepository implements VehicleRepository {
  final FirebaseFirestore _firestore;

  FirebaseVehicleRepository(this._firestore);

  @override
  Stream<List<Vehicle>> getVehicles(String userId) {
    return _firestore
        .collection('vehicles')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => VehicleModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    });
  }

  @override
  Future<void> addVehicle(Vehicle vehicle) async {
    final model = VehicleModel.fromEntity(vehicle);
    await _firestore.collection('vehicles').add(model.toJson());
  }

  @override
  Future<void> updateVehicle(Vehicle vehicle) async {
    final model = VehicleModel.fromEntity(vehicle);
    await _firestore.collection('vehicles').doc(vehicle.id).update(model.toJson());
  }

  @override
  Future<void> deleteVehicle(String vehicleId) async {
    await _firestore.collection('vehicles').doc(vehicleId).delete();
  }
}
