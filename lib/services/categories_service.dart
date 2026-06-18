import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../features/store_features/products/models/category.dart';


class CategoryService {
  final String apiUrl = "https://ecoplat.tn/wp-json/wc/v3";

  Future<List<Category>> getCategories() async {
    try {
      final uri = Uri.parse('$apiUrl/products/categories');

      final consumerKey = dotenv.env['USER_NAME'];
      final consumerSecret = dotenv.env['PASSWORD'];

      if (consumerKey == null || consumerSecret == null) {
        throw Exception('Consumer key or secret is null');
      }

      final basicAuth = 'Basic ${base64Encode(utf8.encode('$consumerKey:$consumerSecret'))}';

      final response = await http.get(
        uri,
        headers: {
          'Authorization': basicAuth,
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load categories: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }
  }
}
