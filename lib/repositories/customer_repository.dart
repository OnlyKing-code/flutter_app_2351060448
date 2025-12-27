import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer.dart';

class CustomerRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Customer> get _customersRef => _db
      .collection('customers')
      .withConverter<Customer>(
        fromFirestore: (snapshot, _) =>
            Customer.fromMap(snapshot.data()!, snapshot.id),
        toFirestore: (customer, _) => customer.toMap(),
      );

  // 1. Thêm Customer
  Future<String> addCustomer(Customer customer) async {
    final docRef = await _customersRef.add(customer);
    return docRef.id;
  }

  // 2. Lấy Customer theo ID
  Future<Customer?> getCustomerById(String customerId) async {
    final doc = await _customersRef.doc(customerId).get();
    return doc.data();
  }

  // 3. Lấy tất cả Customers
  Future<List<Customer>> getAllCustomers() async {
    final snapshot = await _customersRef.get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  // 4. Cập nhật Customer
  Future<void> updateCustomer(String customerId, Customer customer) async {
    await _customersRef.doc(customerId).update(customer.toMap());
  }

  // 5. Xóa Customer - Kiểm tra có đơn hàng đang xử lý không
  Future<void> deleteCustomer(String customerId) async {
    // Kiểm tra đơn hàng đang xử lý
    final ordersSnapshot = await _db
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .where(
          'status',
          whereIn: ['pending', 'confirmed', 'processing', 'shipped'],
        )
        .get();

    if (ordersSnapshot.docs.isNotEmpty) {
      throw Exception(
        'Không thể xóa khách hàng này vì có ${ordersSnapshot.docs.length} đơn hàng đang xử lý',
      );
    }

    await _customersRef.doc(customerId).delete();
  }

  // Stream để theo dõi thay đổi
  Stream<List<Customer>> watchAllCustomers() {
    return _customersRef.snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => doc.data()).toList(),
    );
  }
}
