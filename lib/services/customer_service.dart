import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';

class CustomerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _customers =>
      _firestore.collection('customers');

  // Add Customer
  Future<void> addCustomer(Customer customer) async {
    await _customers.add(customer.toMap());
  }

  // Get Customers
  Stream<List<Customer>> getCustomers() {
    return _customers.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Customer.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  // Update Customer
  Future<void> updateCustomer(Customer customer) async {
    await _customers.doc(customer.id).update(customer.toMap());
  }

  // Delete Customer
  Future<void> deleteCustomer(String id) async {
    await _customers.doc(id).delete();
  }
}