// ---------------------- Order Model ----------------------

class OrderModelForCustomer {
  final int id;
  final String status;
  final String currency;
  final String total;
  final DateTime dateCreated;
  final int customerId;
  final BillingModel billing;
  final List<LineItem> lineItems;
  final String vendorId; 

  OrderModelForCustomer({
    required this.id,
    required this.status,
    required this.currency,
    required this.total,
    required this.dateCreated,
    required this.customerId,
    required this.billing,
    required this.lineItems,
    required this.vendorId,
  });

  factory OrderModelForCustomer.fromJson(Map<String, dynamic> json) {
    return OrderModelForCustomer(
      id: json["id"],
      status: json["status"],
      currency: json["currency"],
      total: json["total"],
      dateCreated: DateTime.parse(json["date_created"]),
      customerId: json["customer_id"],
      billing: BillingModel.fromJson(json["billing"]),
      lineItems: (json["line_items"] as List)
          .map((i) => LineItem.fromJson(i))
          .toList(),
      vendorId: _extractVendorId(json["meta_data"]),
    );
  }

  static String _extractVendorId(List<dynamic> metaData) {
    for (var item in metaData) {
      if (item["key"] == "_dokan_vendor_id") {
        return item["value"];
      }
    }
    return "";
  }
}

// ---------------------- Billing Model ----------------------

class BillingModel {
  final String firstName;
  final String lastName;
  final String phone;
  final String email;

  BillingModel({
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
  });

  factory BillingModel.fromJson(Map<String, dynamic> json) {
    return BillingModel(
      firstName: json["first_name"],
      lastName: json["last_name"],
      phone: json["phone"],
      email: json["email"],
    );
  }
}

// ---------------------- Line Item Model ----------------------

class LineItem {
  final int id;
  final String name;
  final int productId;
  final int quantity;
  final String total;
  final double price;
  final String? image;

  LineItem({
    required this.id,
    required this.name,
    required this.productId,
    required this.quantity,
    required this.total,
    required this.price,
    this.image,
  });

  factory LineItem.fromJson(Map<String, dynamic> json) {
    return LineItem(
      id: json["id"],
      name: json["name"],
      productId: json["product_id"],
      quantity: json["quantity"],
      total: json["total"],
      price: (json["price"] as num).toDouble(),
      image: json["image"],
    );
  }
}
