import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Product> get _productsRef => _db
      .collection('products')
      .withConverter<Product>(
        fromFirestore: (snapshot, _) =>
            Product.fromMap(snapshot.data()!, snapshot.id),
        toFirestore: (product, _) => product.toMap(),
      );

  // 1. Thêm Product
  Future<String> addProduct(Product product) async {
    final docRef = await _productsRef.add(product);
    return docRef.id;
  }

  // 2. Lấy Product theo ID
  Future<Product?> getProductById(String productId) async {
    final doc = await _productsRef.doc(productId).get();
    return doc.data();
  }

  // 3. Lấy tất cả Products
  Future<List<Product>> getAllProducts() async {
    final snapshot = await _productsRef.get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  // 4. Tìm kiếm Products - Tìm trong name, description, brand
  Future<List<Product>> searchProducts(String query) async {
    if (query.isEmpty) return getAllProducts();

    final snapshot = await _productsRef.get();
    final queryLower = query.toLowerCase();

    return snapshot.docs
        .map((doc) => doc.data())
        .where(
          (product) =>
              product.name.toLowerCase().contains(queryLower) ||
              product.description.toLowerCase().contains(queryLower) ||
              product.brand.toLowerCase().contains(queryLower),
        )
        .toList();
  }

  // 5. Lọc Products theo Category
  Future<List<Product>> getProductsByCategory(String category) async {
    final snapshot = await _productsRef
        .where('category', isEqualTo: category)
        .get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  // 6. Cập nhật Product
  Future<void> updateProduct(String productId, Product product) async {
    await _productsRef.doc(productId).update(product.toMap());
  }

  // Cập nhật stock (helper method)
  Future<void> updateStock(String productId, int newStock) async {
    await _productsRef.doc(productId).update({'stock': newStock});
  }

  // Stream để theo dõi thay đổi
  Stream<List<Product>> watchAllProducts() {
    return _productsRef.snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => doc.data()).toList(),
    );
  }

  Stream<List<Product>> watchProductsByCategory(String category) {
    return _productsRef
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
