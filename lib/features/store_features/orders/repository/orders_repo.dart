import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/order_vendor.dart';
import '../../../../core/utils/logger.dart';

class VendorOrdersRepository {
  final String baseUrl = 'https://ecoplat.tn/wp-json/dokan/v1';

  Future<List<OrderModelForCustomer>> getVendorOrders(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/orders'),
        headers: {'Authorization': 'Bearer $token'},
      );

      logger.d("Vendor Orders Response: ${response.statusCode}");

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map((json) => OrderModelForCustomer.fromJson(json))
            .toList();
      } else {
        logger.e("Failed to load vendor orders: ${response.body}");
        throw Exception('Failed to load orders');
      }
    } catch (e) {
      logger.e("Error fetching vendor orders: $e");
      rethrow;
    }
  }

  Future<void> updateOrderStatus({
    required int orderId,
    required String status,
    required String token,
  }) async {
    logger.d("Tokenn $token");
    logger.d("Update Order Status: $orderId, $status");
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/orders/$orderId/?status=wc-$status'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },  
      );

      logger.d("Update Order Status Response: ${response.statusCode}");
      logger.d("Update Order Status Body: ${response.body}");

      if (response.statusCode != 200) {
        throw Exception('Failed to update order status: ${response.body}');
      }
    } catch (e) {
      logger.e("Error updating order status: $e");
      rethrow;
    }
  }
}
