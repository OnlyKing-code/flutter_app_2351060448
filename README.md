
Ứng dụng bán hàng trực tuyến với Firebase Firestore, hỗ trợ quản lý sản phẩm, giỏ hàng và đơn hàng.

## 📋 Yêu cầu hệ thống

- Flutter SDK (>= 3.0.0)
- Dart SDK (>= 3.0.0)
- Android Studio / VS Code
- Git
- Tài khoản Firebase (cho Firestore Database)


### 1. Clone dự án

```bash
git clone <repository-url>
cd flutter_app_2351060448
```

### 2. Cài đặt dependencies

```bash
flutter pub get
```

### 3. Cấu hình Firebase

#### Bước 3.1: Tạo Firebase Project
1. Truy cập [Firebase Console](https://console.firebase.google.com/)
2. Tạo project mới hoặc sử dụng project hiện có
3. Thêm ứng dụng Android với package name: `com.example.app2351060448`

#### Bước 3.2: Cấu hình Firebase cho Flutter
1. Cài đặt Firebase CLI (nếu chưa có):
```bash
npm install -g firebase-tools
```

2. Đăng nhập Firebase:
```bash
firebase login
```

3. Cài đặt FlutterFire CLI:
```bash
dart pub global activate flutterfire_cli
```

4. Cấu hình Firebase cho dự án:
```bash
flutterfire configure
```

Chọn Firebase project và platform (Android) khi được hỏi.

#### Bước 3.3: Tạo Firestore Database
1. Vào Firebase Console > Firestore Database
2. Chọn "Create database"
3. Chọn chế độ: **Test mode** (cho development)
4. Chọn location: `asia-southeast1` (Singapore) hoặc gần nhất

### 4. Chạy ứng dụng

#### Trên Android Emulator:
```bash
flutter run
```

#### Trên thiết bị thật:
1. Bật Developer Mode và USB Debugging trên điện thoại
2. Kết nối điện thoại với máy tính
3. Chạy:
```bash
flutter run
```


### Lần đầu sử dụng

1. **Đăng ký tài khoản**
   - Mở app lần đầu sẽ hiển thị màn hình đăng nhập
   - Nhấn "Đăng ký ngay" để tạo tài khoản mới
   - Điền đầy đủ thông tin: Email, Họ tên, Số điện thoại, Địa chỉ, Thành phố, Mã bưu điện
   - Nhấn "Đăng ký"

2. **Thêm dữ liệu mẫu**
   - Sau khi đăng nhập, vào tab "Sản phẩm"
   - Nếu chưa có sản phẩm, nhấn nút **"Thêm dữ liệu mẫu (Seeding)"**
   - Hệ thống sẽ tự động thêm 15 sản phẩm mẫu vào database

### Các tính năng chính

#### 🏠 Trang chủ
- Hiển thị thông tin người dùng
- Điều hướng nhanh đến các tính năng

#### 📦 Quản lý sản phẩm
- **Xem danh sách**: Chuyển đổi giữa Grid/List view
- **Tìm kiếm**: Tìm theo tên, mô tả sản phẩm
- **Lọc**: Theo danh mục (Electronics, Clothing, Food, Books, Toys)
- **Lọc giá**: Nhập giá min-max
- **Chi tiết sản phẩm**: Xem thông tin đầy đủ, đánh giá, tồn kho

#### 🛒 Giỏ hàng
- Thêm sản phẩm vào giỏ từ trang chi tiết
- Tăng/giảm số lượng (không vượt quá tồn kho)
- Xóa sản phẩm khỏi giỏ
- Tính tổng tiền tự động
- **Lưu ý**: Mỗi tài khoản có giỏ hàng riêng biệt

#### 📝 Đặt hàng
- Nhập địa chỉ giao hàng
- Chọn phương thức thanh toán (COD/Card/Bank Transfer)
- Thêm ghi chú (tùy chọn)
- Hệ thống tự động:
  - Kiểm tra số lượng tồn kho
  - Giảm stock khi đặt hàng thành công
  - Tính phí ship (₫30,000)

#### 📋 Quản lý đơn hàng
- Xem danh sách đơn hàng của mình
- Theo dõi trạng thái đơn (Pending, Confirmed, Processing, Shipped, Delivered, Cancelled)
- Xem chi tiết đơn hàng
- **Hủy đơn**: Chỉ được hủy khi trạng thái = "Pending" (số lượng sản phẩm sẽ tự động được hoàn lại)

## 🏗️ Cấu trúc dự án

```
lib/
├── main.dart                   # Entry point
├── models/                     # Data models
│   ├── customer.dart
│   ├── product.dart
│   └── order.dart
├── repositories/               # Repository pattern
│   ├── customer_repository.dart
│   ├── product_repository.dart
│   └── order_repository.dart
├── providers/                  # State management
│   └── cart_provider.dart
├── screens/                    # UI screens
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart
│   ├── product_list_screen.dart
│   ├── product_detail_screen.dart
│   ├── cart_screen.dart
│   ├── order_list_screen.dart
│   └── order_detail_screen.dart
└── services/
    └── firestore_service.dart  # Firebase service
```

## 🔧 Xử lý lỗi thường gặp

### Lỗi: Firebase not configured
**Giải pháp**: Chạy lại `flutterfire configure` trong thư mục dự án

### Lỗi: Package name mismatch
**Giải pháp**: 
1. Kiểm tra `android/app/build.gradle.kts`
2. Đảm bảo `applicationId` = `com.example.2351060448`
3. Đảm bảo `namespace` = `com.example.2351060448`

### Lỗi: Firestore permissions denied
**Giải pháp**:
1. Vào Firebase Console > Firestore Database > Rules
2. Thay đổi rules thành:
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```
*Lưu ý: Rules này chỉ dùng cho development. Production cần rules bảo mật hơn.*

### App build failed
**Giải pháp**:
```bash
flutter clean
flutter pub get
flutter run
```

## 📱 Test trên nhiều tài khoản

1. Đăng ký tài khoản A → Thêm sản phẩm vào giỏ
2. Đăng xuất
3. Đăng ký tài khoản B
4. Kiểm tra giỏ hàng phải **trống** (không thấy sản phẩm của tài khoản A)
5. Đăng nhập lại tài khoản A → Giỏ hàng vẫn giữ nguyên

## 🗄️ Cấu trúc Firestore Database

### Collection: `customers`
- customerId (Document ID)
- email, fullName, phoneNumber
- address, city, postalCode
- createdAt, isActive

### Collection: `products`
- productId (Document ID)
- name, description, price
- category, brand, stock
- imageUrl, rating, reviewCount
- isAvailable, createdAt

### Collection: `orders`
- orderId (Document ID)
- customerId
- items (Array of OrderItems)
- subtotal, shippingFee, total
- orderDate, shippingAddress
- status, paymentMethod, paymentStatus
- notes

## 📄 License

Project học tập - OnlyKingStore
Package: `com.example.2351060448`

## 🆘 Hỗ trợ

Nếu gặp vấn đề, kiểm tra:
1. Flutter doctor: `flutter doctor -v`
2. Firebase connection: Xem logs trong console
3. Dependencies: `flutter pub outdated`
