import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order.dart';
import '../models/product.dart';

class OrderRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<OrderModel> get _ordersRef => _db
      .collection('orders')
      .withConverter<OrderModel>(
        fromFirestore: (snapshot, _) =>
            OrderModel.fromMap(snapshot.data()!, snapshot.id),
        toFirestore: (order, _) => order.toMap(),
      );

  CollectionReference<Product> get _productsRef => _db
      .collection('products')
      .withConverter<Product>(
        fromFirestore: (snapshot, _) =>
            Product.fromMap(snapshot.data()!, snapshot.id),
        toFirestore: (product, _) => product.toMap(),
      );

  // 1. Đặt Hàng (Create Order)
  Future<String> createOrder(OrderModel order) async {
    return await _db.runTransaction<String>((transaction) async {
      // Kiểm tra stock đủ cho tất cả items
      final productDocs = <String, DocumentSnapshot<Product>>{};

      for (final item in order.items) {
        final productDoc = await transaction.get(
          _productsRef.doc(item.productId),
        );

        if (!productDoc.exists) {
          throw Exception('Sản phẩm ${item.productName} không tồn tại');
        }

        final product = productDoc.data()!;

        // Validate: stock >= quantity cho mỗi product
        if (product.stock < item.quantity) {
          throw Exception(
            'Sản phẩm ${item.productName} chỉ còn ${product.stock} sản phẩm, '
            'không đủ cho số lượng ${item.quantity} yêu cầu',
          );
        }

        productDocs[item.productId] = productDoc;
      }

      // Tạo order với status = "pending"
      final docRef = _ordersRef.doc();
      final newOrder = OrderModel(
        orderId: docRef.id,
        customerId: order.customerId,
        items: order.items,
        subtotal: order.subtotal,
        shippingFee: order.shippingFee,
        total: order.total,
        orderDate: order.orderDate,
        shippingAddress: order.shippingAddress,
        status: 'pending',
        paymentMethod: order.paymentMethod,
        paymentStatus: 'pending',
        notes: order.notes,
      );

      transaction.set(docRef, newOrder);

      // Giảm stock của từng product
      for (final item in order.items) {
        final productDoc = productDocs[item.productId]!;
        final product = productDoc.data()!;
        final newStock = product.stock - item.quantity;

        transaction.update(_productsRef.doc(item.productId), {
          'stock': newStock,
        });
      }

      return docRef.id;
    });
  }

  // 2. Cập nhật Trạng thái Đơn hàng
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    final orderDoc = await _ordersRef.doc(orderId).get();

    if (!orderDoc.exists) {
      throw Exception('Đơn hàng không tồn tại');
    }

    final order = orderDoc.data()!;
    final oldStatus = order.status;

    // Nếu cancel: tăng stock lại
    if (newStatus == 'cancelled' && oldStatus != 'cancelled') {
      await _db.runTransaction((transaction) async {
        for (final item in order.items) {
          final productDoc = await transaction.get(
            _productsRef.doc(item.productId),
          );

          if (productDoc.exists) {
            final product = productDoc.data()!;
            final newStock = product.stock + item.quantity;

            transaction.update(_productsRef.doc(item.productId), {
              'stock': newStock,
            });
          }
        }

        transaction.update(_ordersRef.doc(orderId), {'status': newStatus});
      });
    } else {
      // Cập nhật status thông thường
      await _ordersRef.doc(orderId).update({'status': newStatus});
    }
  }

  // 3. Lấy đơn hàng của Customer - Sắp xếp theo orderDate giảm dần
  Future<List<OrderModel>> getOrdersByCustomer(String customerId) async {
    final snapshot = await _ordersRef
        .where('customerId', isEqualTo: customerId)
        .orderBy('orderDate', descending: true)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  // 4. Lấy đơn hàng theo Trạng thái
  Future<List<OrderModel>> getOrdersByStatus(String status) async {
    final snapshot = await _ordersRef
        .where('status', isEqualTo: status)
        .orderBy('orderDate', descending: true)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  // 5. Lấy đơn hàng theo ID
  Future<OrderModel?> getOrderById(String orderId) async {
    final doc = await _ordersRef.doc(orderId).get();
    return doc.data();
  }

  // Stream để theo dõi đơn hàng của customer
  Stream<List<OrderModel>> watchOrdersByCustomer(String customerId) {
    return _ordersRef
        .where('customerId', isEqualTo: customerId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Stream để theo dõi đơn hàng theo status
  Stream<List<OrderModel>> watchOrdersByStatus(String status) {
    return _ordersRef
        .where('status', isEqualTo: status)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
