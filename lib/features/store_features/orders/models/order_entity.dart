import '../../../customer_features/addToOrder/state/cart_state.dart';

class OrderEntity {
  final int? id;
  final int customerId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String note;
  final List<CartItem> products;


  OrderEntity({
    this.id,
    required this.customerId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.note,
    required this.products,
  });

  Map<String, dynamic> toJson() => {
    "payment_method": "konnect",
    "payment_method_title": "Paiement Konnect",
    "set_paid": false,
    "status": "pending",
    "customer_id": customerId,
    "billing": {
      "first_name": firstName,
      "last_name": lastName,
      "email": email,
      "phone": phone,
    },

    /// BUILD line items FROM CART LIST
    "line_items": products
        .map((item) => {
      "product_id": item.product.id,
      "quantity": item.quantity,
    })
        .toList(),

    "meta_data": [
      {"key": "_order_note", "value": note},
    ],
  };


}


