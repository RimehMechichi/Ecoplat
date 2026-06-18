class OrderModel {
  final int id;
  final String status;
  final String currency;
  final String total;
  final String paymentMethod;
  final String paymentMethodTitle;
  final String dateCreated;
  final List<OrderItem> items;


  OrderModel({
    required this.id,
    required this.status,
    required this.currency,
    required this.total,
    required this.paymentMethod,
    required this.paymentMethodTitle,
    required this.dateCreated,
    required this.items,
  });


  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      status: json['status'],
      currency: json['currency'],
      total: json['total'],
      paymentMethod: json['payment_method'],
      paymentMethodTitle: json['payment_method_title'],
      dateCreated: json['date_created'],
      items: (json['line_items'] as List)
          .map((e) => OrderItem.fromJson(e))
          .toList(),
    );
  }


  Map<String, dynamic> toJson() => {
    'id': id,
    'status': status,
    'currency': currency,
    'total': total,
    'payment_method': paymentMethod,
    'payment_method_title': paymentMethodTitle,
    'date_created': dateCreated,
    'line_items': items.map((e) => e.toJson()).toList(),
  };
}


class OrderItem {
  final int id;
  final String name;
  final int quantity;
  final String total;


  OrderItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.total,
  });


  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      name: json['name'],
      quantity: json['quantity'],
      total: json['total'],
    );
  }


  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'total': total,
  };
}