import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/delivery_boy_model.dart';

class DeliveryBoyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _deliveryBoys =>
      _firestore.collection('delivery_boys');

  // Add Delivery Boy
  Future<void> addDeliveryBoy(DeliveryBoy boy) async {
    await _deliveryBoys.add(boy.toMap());
  }

  // Get Delivery Boys
  Stream<List<DeliveryBoy>> getDeliveryBoys() {
    return _deliveryBoys.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return DeliveryBoy.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  // Update Delivery Boy
  Future<void> updateDeliveryBoy(DeliveryBoy boy) async {
    await _deliveryBoys.doc(boy.id).update(boy.toMap());
  }

  // Delete Delivery Boy
  Future<void> deleteDeliveryBoy(String id) async {
    await _deliveryBoys.doc(id).delete();
  }
}