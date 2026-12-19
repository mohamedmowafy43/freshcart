/// One product line inside an order.
/// The name and price are copied, so old orders stay correct
/// even if the product price changes later.
class OrderItem {
  final String productId;
  final String name;
  final double price;
  final int quantity;

  OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  double get total => price * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'],
      name: json['name'],
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'],
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'name': name,
        'price': price,
        'quantity': quantity,
      };
}

class Order {
  static const String placed = 'Placed';
  static const String delivered = 'Delivered';
  static const String cancelled = 'Cancelled';

  final String id;
  final DateTime date;
  final List<OrderItem> items;
  final double deliveryFee;
  final String customerName;
  final String phone;
  final String address;
  final String deliverySlot;
  final String paymentMethod;
  String status;

  Order({
    required this.id,
    required this.date,
    required this.items,
    required this.deliveryFee,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.deliverySlot,
    required this.paymentMethod,
    this.status = placed,
  });

  double get subtotal {
    double sum = 0;
    for (final item in items) {
      sum += item.total;
    }
    return sum;
  }

  double get total => subtotal + deliveryFee;

  int get itemCount {
    int count = 0;
    for (final item in items) {
      count += item.quantity;
    }
    return count;
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    final List<OrderItem> items = [];
    for (final item in json['items']) {
      items.add(OrderItem.fromJson(item));
    }
    return Order(
      id: json['id'],
      date: DateTime.parse(json['date']),
      items: items,
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      customerName: json['customerName'],
      phone: json['phone'],
      address: json['address'],
      deliverySlot: json['deliverySlot'],
      paymentMethod: json['paymentMethod'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'items': items.map((item) => item.toJson()).toList(),
        'deliveryFee': deliveryFee,
        'customerName': customerName,
        'phone': phone,
        'address': address,
        'deliverySlot': deliverySlot,
        'paymentMethod': paymentMethod,
        'status': status,
      };
}
