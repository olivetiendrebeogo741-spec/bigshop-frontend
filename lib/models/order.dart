class OrderItem {
  final String name;
  final double price;
  final String imageUrl;
  final int quantity;

  OrderItem({
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      imageUrl: (json['imageUrl'] as String?) ?? '',
      quantity: (json['quantity'] as num).toInt(),
    );
  }
}

class Order {
  final String id;
  final String customerName;
  final String phone;
  final String deliveryAddress;
  final List<OrderItem> items;
  final double totalAmount;
  final String status;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.deliveryAddress,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['_id'] as String,
      customerName: json['customerName'] as String,
      phone: json['phone'] as String,
      deliveryAddress: (json['deliveryAddress'] as String?) ?? '',
      items: (json['items'] as List<dynamic>)
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
