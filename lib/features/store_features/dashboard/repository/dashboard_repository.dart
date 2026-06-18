import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../../../services/auth_local_storage.dart';
import '../../../../core/utils/logger.dart';
import '../model/store_stats.dart';

final dashboardRepositoryProvider = Provider((ref) => DashboardRepository());

class DashboardRepository {
  final String baseUrl = 'https://ecoplat.tn/wp-json/dokan/v1';

  Future<StoreStats> fetchStoreStats() async {
    try {
      // Get authentication token
      final user = await AuthLocalStorage.getUser();
      if (user == null || user.token.isEmpty) {
        throw Exception('User not authenticated');
      }

      final token = user.token;
      final headers = {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      };

      // Fetch all products counts in parallel
      final publishedProductsFuture = _fetchProductsCount(headers, 'publish');
      final draftProductsFuture = _fetchProductsCount(headers, 'draft');
      final allProductsFuture = _fetchProductsCount(headers, null);

      // Fetch orders
      final ordersFuture = _fetchOrders(headers);

      // Wait for all requests to complete
      final results = await Future.wait([
        publishedProductsFuture,
        draftProductsFuture,
        allProductsFuture,
        ordersFuture,
      ]);

      final publishedProducts = results[0] as int;
      final draftProducts = results[1] as int;
      final totalProducts = results[2] as int;
      final orders = results[3] as List<Map<String, dynamic>>;

      // Calculate order statistics
      int totalOrders = orders.length;
      int pendingOrders = 0;
      int processingOrders = 0;
      int completedOrders = 0;
      double totalSales = 0.0;

      // Calculate weekly sales (last 7 days)
      final now = DateTime.now();
      final sevenDaysAgo = now.subtract(const Duration(days: 7));
      final weeklySales = List<double>.filled(7, 0.0);

      for (var order in orders) {
        final status = order['status'] as String?;

        // Count orders by status
        if (status == 'pending' || status == 'wc-pending') {
          pendingOrders++;
        } else if (status == 'processing' || status == 'wc-processing') {
          processingOrders++;
        } else if (status == 'completed' || status == 'wc-completed') {
          completedOrders++;
        }

        // Calculate total sales from completed orders
        if (status == 'completed' || status == 'wc-completed') {
          final total = order['total'];
          if (total != null) {
            totalSales += double.tryParse(total.toString()) ?? 0.0;
          }
        }

        // Calculate weekly sales
        final dateCreated = order['date_created'] as String?;
        if (dateCreated != null) {
          try {
            final orderDate = DateTime.parse(dateCreated);
            if (orderDate.isAfter(sevenDaysAgo)) {
              final dayIndex = now.difference(orderDate).inDays;
              if (dayIndex >= 0 && dayIndex < 7) {
                final total = order['total'];
                if (total != null) {
                  weeklySales[6 - dayIndex] +=
                      double.tryParse(total.toString()) ?? 0.0;
                }
              }
            }
          } catch (e) {
            logger.e('Error parsing order date: $e');
          }
        }
      }

      logger.d(
        'Dashboard Stats - Products: $totalProducts (Published: $publishedProducts, Draft: $draftProducts)',
      );
      logger.d(
        'Dashboard Stats - Orders: $totalOrders (Pending: $pendingOrders, Processing: $processingOrders, Completed: $completedOrders)',
      );
      logger.d('Dashboard Stats - Total Sales: $totalSales');
      logger.d('Dashboard Stats - Weekly Sales: $weeklySales');

      return StoreStats(
        totalSales: totalSales,
        totalOrders: totalOrders,
        totalProducts: totalProducts,
        pendingOrders: pendingOrders,
        completedOrders: completedOrders,
        processingOrders: processingOrders,
        publishedProducts: publishedProducts,
        draftProducts: draftProducts,
        weeklySales: weeklySales,
      );
    } catch (e, stackTrace) {
      logger.e(
        'Error fetching store stats: $e',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<int> _fetchProductsCount(
    Map<String, String> headers,
    String? status,
  ) async {
    try {
      final queryParams = <String, String>{
        'per_page': '1', // We only need the count, not the actual products
        'page': '1',
      };

      if (status != null) {
        queryParams['status'] = status;
      }

      final uri = Uri.parse(
        '$baseUrl/products',
      ).replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        // Get total count from X-WP-Total header if available
        final totalHeader = response.headers['x-wp-total'];
        if (totalHeader != null) {
          return int.tryParse(totalHeader) ?? data.length;
        }
        return data.length;
      } else {
        logger.e(
          'Failed to fetch products count (status: $status): ${response.statusCode}',
        );
        return 0;
      }
    } catch (e) {
      logger.e('Error fetching products count (status: $status): $e');
      return 0;
    }
  }

  Future<List<Map<String, dynamic>>> _fetchOrders(
    Map<String, String> headers,
  ) async {
    try {
      final uri = Uri.parse('$baseUrl/orders');
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        logger.e('Failed to fetch orders: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      logger.e('Error fetching orders: $e');
      return [];
    }
  }
}
