import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/logger.dart';
import '../features/store_features/products/models/category.dart';

class CategoryService {
  Future<List<Category>> getCategories() async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.productCategories}');

      final consumerKey = dotenv.env['USER_NAME'];
      final consumerSecret = dotenv.env['PASSWORD'];

      if (consumerKey == null || consumerSecret == null) {
        throw Exception(AppStrings.apiConfigMissing);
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
        throw Exception('${AppStrings.errorLoadingCategories}: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error fetching categories: $e');
      throw Exception('${AppStrings.errorLoadingCategories}: $e');
    }
  }
}