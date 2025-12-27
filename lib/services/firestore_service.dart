import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer.dart';
import '../models/product.dart';
import '../models/order.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Typed Collection References
  CollectionReference<Customer> get customersRef => _db
      .collection('customers')
      .withConverter<Customer>(
        fromFirestore: (snapshot, _) =>
            Customer.fromMap(snapshot.data()!, snapshot.id),
        toFirestore: (customer, _) => customer.toMap(),
      );

  CollectionReference<Product> get productsRef => _db
      .collection('products')
      .withConverter<Product>(
        fromFirestore: (snapshot, _) =>
            Product.fromMap(snapshot.data()!, snapshot.id),
        toFirestore: (product, _) => product.toMap(),
      );

  CollectionReference<OrderModel> get ordersRef => _db
      .collection('orders')
      .withConverter<OrderModel>(
        fromFirestore: (snapshot, _) =>
            OrderModel.fromMap(snapshot.data()!, snapshot.id),
        toFirestore: (order, _) => order.toMap(),
      );

  // Seeding method
  Future<void> seedProducts() async {
    final batch = _db.batch();

    final products = [
      // Electronics
      Product(
        productId: '',
        name: 'iPhone 15 Pro',
        description: 'Màn hình Super Retina XDR, Chip A17 Pro.',
        price: 28990000,
        category: 'Electronics',
        brand: 'Apple',
        stock: 10,
        imageUrl:
            'https://images.unsplash.com/photo-1696446701796-da61225697cc',
        rating: 4.9,
        reviewCount: 150,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      Product(
        productId: '',
        name: 'MacBook Air M2',
        description: 'Siêu mỏng nhẹ, hiệu năng cực đỉnh.',
        price: 24500000,
        category: 'Electronics',
        brand: 'Apple',
        stock: 5,
        imageUrl:
            'https://images.unsplash.com/photo-1611186871348-71ce4ee4c3ad',
        rating: 4.8,
        reviewCount: 95,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      Product(
        productId: '',
        name: 'Sony WH-1000XM5',
        description: 'Chống ồn đỉnh cao, âm thanh trung thực.',
        price: 8490000,
        category: 'Electronics',
        brand: 'Sony',
        stock: 15,
        imageUrl:
            'https://images.unsplash.com/photo-1660049445100-344cb89d5af2',
        rating: 4.7,
        reviewCount: 210,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      // Clothing
      Product(
        productId: '',
        name: 'Áo thun Cotton',
        description: 'Chất liệu thoáng mát, thấm hút mồ hôi.',
        price: 250000,
        category: 'Clothing',
        brand: 'Uniqlo',
        stock: 100,
        imageUrl:
            'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab',
        rating: 4.5,
        reviewCount: 450,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      Product(
        productId: '',
        name: 'Quần Jean Slim Fit',
        description: 'Form dáng chuẩn, bền đẹp.',
        price: 550000,
        category: 'Clothing',
        brand: 'Levis',
        stock: 50,
        imageUrl: 'https://images.unsplash.com/photo-1542272604-787c3835535d',
        rating: 4.6,
        reviewCount: 120,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      Product(
        productId: '',
        name: 'Áo khoác Bomber',
        description: 'Phong cách trẻ trung, năng động.',
        price: 850000,
        category: 'Clothing',
        brand: 'Zara',
        stock: 20,
        imageUrl:
            'https://images.unsplash.com/photo-1591047139829-d91aecb6caea',
        rating: 4.4,
        reviewCount: 85,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      // Food
      Product(
        productId: '',
        name: 'Snack Khoai Tây',
        description: 'Giòn tan, hương vị tự nhiên.',
        price: 15000,
        category: 'Food',
        brand: 'Lays',
        stock: 200,
        imageUrl:
            'https://images.unsplash.com/photo-1566478489297-f6963a6309bb',
        rating: 4.2,
        reviewCount: 1200,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      Product(
        productId: '',
        name: 'Socola Sữa đen',
        description: 'Nguyên chất, ít đường.',
        price: 45000,
        category: 'Food',
        brand: 'Marou',
        stock: 80,
        imageUrl:
            'https://images.unsplash.com/photo-1511381939415-e44015466834',
        rating: 4.8,
        reviewCount: 300,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      Product(
        productId: '',
        name: 'Mì gói Hảo Hảo',
        description: 'Vị tôm chua cay huyền thoại.',
        price: 4000,
        category: 'Food',
        brand: 'Acecook',
        stock: 500,
        imageUrl:
            'https://images.unsplash.com/photo-1569718212165-3a8278d5f624',
        rating: 4.9,
        reviewCount: 5000,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      // Books
      Product(
        productId: '',
        name: 'Flutter for Beginners',
        description: 'Hướng dẫn tự học Flutter từ cơ bản.',
        price: 350000,
        category: 'Books',
        brand: 'Packt',
        stock: 40,
        imageUrl: 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c',
        rating: 4.7,
        reviewCount: 65,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      Product(
        productId: '',
        name: 'Clean Code',
        description: 'Cuốn sách gối đầu giường của lập trình viên.',
        price: 420000,
        category: 'Books',
        brand: 'Pearson',
        stock: 25,
        imageUrl:
            'https://images.unsplash.com/photo-1532012197367-bb83f5ff19f0',
        rating: 4.9,
        reviewCount: 850,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      Product(
        productId: '',
        name: 'Nhà Giả Kim',
        description: 'Hành trình đi tìm kho báu của chàng chăn cừu.',
        price: 79000,
        category: 'Books',
        brand: 'NXB Trẻ',
        stock: 150,
        imageUrl:
            'https://images.unsplash.com/photo-1512820790803-83ca734da794',
        rating: 4.8,
        reviewCount: 2500,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      // Toys
      Product(
        productId: '',
        name: 'Lego Star Wars',
        description: 'Mô hình chiến hạm Millennium Falcon.',
        price: 1590000,
        category: 'Toys',
        brand: 'LEGO',
        stock: 12,
        imageUrl:
            'https://images.unsplash.com/photo-1585366119957-e9730b6d0f60',
        rating: 4.9,
        reviewCount: 320,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      Product(
        productId: '',
        name: 'Rubik 3x3',
        description: 'Rubik xoay mượt, chất liệu nhựa ABS.',
        price: 120000,
        category: 'Toys',
        brand: 'MoYu',
        stock: 60,
        imageUrl:
            'https://images.unsplash.com/photo-1591991731833-b4807cf7ef94',
        rating: 4.6,
        reviewCount: 180,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
      Product(
        productId: '',
        name: 'Gấu bông Teddy',
        description: 'Chất liệu bông mềm mại, an toàn cho bé.',
        price: 250000,
        category: 'Toys',
        brand: 'No Brand',
        stock: 30,
        imageUrl: 'https://images.unsplash.com/photo-1559454403-b8fb88521f11',
        rating: 4.7,
        reviewCount: 95,
        isAvailable: true,
        createdAt: DateTime.now(),
      ),
    ];

    for (var product in products) {
      final docRef = productsRef.doc();
      batch.set(docRef, product);
    }

    await batch.commit();
  }

  // Example Method: Check connection or fetch data
  Future<void> testConnection() async {
    try {
      await _db.collection('test').doc('ping').set({
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('Firebase connection successful!');
    } catch (e) {
      print('Firebase connection failed: $e');
    }
  }
}
