import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String orderId;
  final String userId;
  final String customerName;
  final String phone;
  final String address;
  final String city;
  final String postalCode;
  final List<OrderItem> items;
  final double totalAmount;
  final String orderStatus;
  final String paymentMethod;
  final DateTime createdAt;

  OrderModel({
    required this.orderId,
    required this.userId,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.items,
    required this.totalAmount,
    this.orderStatus = 'Pending',
    this.paymentMethod = 'Cash on Delivery',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'userId': userId,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'city': city,
      'postalCode': postalCode,
      'items': items.map((i) => i.toMap()).toList(),
      'totalAmount': totalAmount,
      'orderStatus': orderStatus,
      'paymentMethod': paymentMethod,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      orderId: map['orderId'] ?? '',
      userId: map['userId'] ?? '',
      customerName: map['customerName'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      postalCode: map['postalCode'] ?? '',
      items: (map['items'] as List).map((i) => OrderItem.fromMap(i)).toList(),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      orderStatus: map['orderStatus'] ?? 'Pending',
      paymentMethod: map['paymentMethod'] ?? 'Cash on Delivery',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}

class OrderItem {
  final String productId;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;
  final String size;
  final String color;

  OrderItem({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.size,
    required this.color,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
      'size': size,
      'color': color,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
      size: map['size'] ?? '',
      color: map['color'] ?? '',
    );
  }
}
