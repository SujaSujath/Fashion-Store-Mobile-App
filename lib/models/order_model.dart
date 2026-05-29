import 'cart_item.dart';

class OrderModel {
  final String id;
  final String userId;
  final List<CartItem> items;
  final double totalAmount;
  final String shippingName;
  final String shippingAddress;
  final String shippingCity;
  final DateTime orderDate;
  final String status; // 'Processing', 'Shipped', 'Delivered'

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.shippingName,
    required this.shippingAddress,
    required this.shippingCity,
    required this.orderDate,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'shippingName': shippingName,
      'shippingAddress': shippingAddress,
      'shippingCity': shippingCity,
      'orderDate': orderDate.toIso8601String(),
      'status': status,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    final List<dynamic> itemsList = map['items'] ?? [];
    return OrderModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      items: itemsList.map((item) => CartItem.fromMap(item as Map<String, dynamic>)).toList(),
      totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
      shippingName: map['shippingName'] ?? '',
      shippingAddress: map['shippingAddress'] ?? '',
      shippingCity: map['shippingCity'] ?? '',
      orderDate: DateTime.parse(map['orderDate'] ?? DateTime.now().toIso8601String()),
      status: map['status'] ?? 'Processing',
    );
  }
}
