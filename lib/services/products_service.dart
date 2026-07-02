import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../core/core.dart';
import '../core/constants/app_constants.dart';
import 'base_service.dart';
import '../features/store_features/products/models/product.dart';

class ProductService extends BaseService {
  ProductService({required super.apiUrl});

  // ============================================================
  // GET ALL PRODUCTS with pagination and filters
  // ============================================================
  Future<List<Product>> getProducts({
    int perPage = 20,
    int page = 1,
    int? vendorId,
    int? categoryId,
    String? searchQuery,
    String? status,
    String? orderBy = 'date',
    String? order = 'desc',
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'per_page': perPage,
        'page': page,
        'orderby': orderBy,
        'order': order,
      };

      if (vendorId != null) queryParams['vendor_id'] = vendorId;
      if (categoryId != null) queryParams['category'] = categoryId;
      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParams['search'] = searchQuery;
      }
      if (status != null && status.isNotEmpty) queryParams['status'] = status;

      final consumerKey = dotenv.env['USER_NAME'];
      final consumerSecret = dotenv.env['PASSWORD'];

      if (consumerKey == null || consumerSecret == null) {
        throw ServerException(
          message: AppStrings.apiConfigMissing,
          statusCode: 500,
        );
      }

      final basicAuth =
          'Basic ${base64Encode(utf8.encode('$consumerKey:$consumerSecret'))}';

      final dio = Dio();
      final response = await dio.get(
        '${AppConstants.baseUrl}${AppConstants.products}',
        queryParameters: queryParams,
        options: Options(
          headers: {'Authorization': basicAuth, 'Accept': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((product) => Product.fromJson(product)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorLoadingProducts,
        statusCode: 500,
      );
    }
  }

  // ============================================================
  // GET PRODUCT BY ID
  // ============================================================
  Future<Product> getProductById(int productId) async {
    try {
      final consumerKey = dotenv.env['USER_NAME'];
      final consumerSecret = dotenv.env['PASSWORD'];

      if (consumerKey == null || consumerSecret == null) {
        throw ServerException(
          message: AppStrings.apiConfigMissing,
          statusCode: 500,
        );
      }

      final basicAuth =
          'Basic ${base64Encode(utf8.encode('$consumerKey:$consumerSecret'))}';

      final dio = Dio();
      final response = await dio.get(
        '${AppConstants.baseUrl}${AppConstants.productById}/$productId',
        options: Options(
          headers: {'Authorization': basicAuth, 'Accept': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        return Product.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorLoadingProduct,
        statusCode: 500,
      );
    }
  }

  // ============================================================
  // GET PRODUCTS BY STORE
  // ============================================================
  Future<List<Product>> getProductsByStore(
    int storeId, {
    int perPage = 20,
    int page = 1,
  }) async {
    try {
      final response = await get(
        '${AppConstants.baseUrl}${AppConstants.storeById}/$storeId/products',
        queryParameters: {'per_page': perPage, 'page': page},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((product) => Product.fromJson(product)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorLoadingVendorProducts,
        statusCode: 500,
      );
    }
  }

  // ============================================================
  // GET PRODUCTS BY CATEGORY
  // ============================================================
  Future<List<Product>> getProductsByCategory(
    int categoryId, {
    int perPage = 20,
    int page = 1,
  }) async {
    try {
      final consumerKey = dotenv.env['USER_NAME'];
      final consumerSecret = dotenv.env['PASSWORD'];

      if (consumerKey == null || consumerSecret == null) {
        throw ServerException(
          message: AppStrings.apiConfigMissing,
          statusCode: 500,
        );
      }

      final basicAuth =
          'Basic ${base64Encode(utf8.encode('$consumerKey:$consumerSecret'))}';

      final dio = Dio();
      final response = await dio.get(
        '${AppConstants.baseUrl}${AppConstants.products}',
        queryParameters: {
          'category': categoryId,
          'per_page': perPage,
          'page': page,
        },
        options: Options(
          headers: {'Authorization': basicAuth, 'Accept': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((product) => Product.fromJson(product)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorLoadingCategoryProducts,
        statusCode: 500,
      );
    }
  }

  // ============================================================
  // GET PRODUCTS BY TAG
  // ============================================================
  Future<List<Product>> getProductsByTag(
    String tag, {
    int perPage = 20,
    int page = 1,
  }) async {
    try {
      final consumerKey = dotenv.env['USER_NAME'];
      final consumerSecret = dotenv.env['PASSWORD'];

      if (consumerKey == null || consumerSecret == null) {
        throw ServerException(
          message: AppStrings.apiConfigMissing,
          statusCode: 500,
        );
      }

      final basicAuth =
          'Basic ${base64Encode(utf8.encode('$consumerKey:$consumerSecret'))}';

      final dio = Dio();
      final response = await dio.get(
        '${AppConstants.baseUrl}${AppConstants.products}',
        queryParameters: {'tag': tag, 'per_page': perPage, 'page': page},
        options: Options(
          headers: {'Authorization': basicAuth, 'Accept': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((product) => Product.fromJson(product)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorLoadingTagProducts,
        statusCode: 500,
      );
    }
  }

  // ============================================================
  // GET MY PRODUCTS (Vendor's own products)
  // ============================================================
  Future<List<Product>> getMyProducts({
    required String token,
    String? status,
    int perPage = 20,
    int page = 1,
  }) async {
    try {
      final queryParams = <String, dynamic>{'per_page': perPage, 'page': page};

      if (status != null && status != 'all') {
        queryParams['status'] = status;
      }

      final response = await get(
        '${AppConstants.baseUrl}${AppConstants.productVendor}',
        token: token,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((product) => Product.fromJson(product)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorLoadingMyProducts,
        statusCode: 500,
      );
    }
  }

  // ============================================================
  // CREATE PRODUCT
  // ============================================================
  Future<Product> createProduct(
    Map<String, dynamic> productData,
    String token,
  ) async {
    try {
      final response = await post(
        '${AppConstants.baseUrl}${AppConstants.productCreate}',
        data: productData,
        token: token,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Product.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorCreatingProduct,
        statusCode: 500,
      );
    }
  }

  // ============================================================
  // UPDATE PRODUCT
  // ============================================================
  Future<Product> updateProduct(
    int id,
    Map<String, dynamic> productData,
    String token,
  ) async {
    try {
      final response = await post(
        '${AppConstants.baseUrl}${AppConstants.productUpdate}/$id',
        data: productData,
        token: token,
      );

      if (response.statusCode == 200) {
        return Product.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorUpdatingProduct,
        statusCode: 500,
      );
    }
  }

  // ============================================================
  // DELETE PRODUCT
  // ============================================================
  Future<void> deleteProduct(int id, String token) async {
    try {
      final response = await delete(
        '${AppConstants.baseUrl}${AppConstants.productDelete}/$id',
        token: token,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 202 ||
          response.statusCode == 204) {
        return;
      }

      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorDeletingProduct,
        statusCode: 500,
      );
    }
  }

  // ============================================================
  // UPLOAD IMAGE
  // ============================================================
  Future<int> uploadImage(File file, String token) async {
    try {
      final response = await uploadFile(
        '${AppConstants.baseUrl}/wp/v2/media',
        filePath: file.path,
        fieldName: 'file',
        token: token,
      );

      if (response.statusCode == 201) {
        return response.data['id'] as int;
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw UploadException(
        message: AppStrings.imageUploadError,
        statusCode: 500,
      );
    }
  }

  // ============================================================
  // SEARCH PRODUCTS
  // ============================================================
  Future<List<Product>> searchProducts(
    String query, {
    int perPage = 20,
    int page = 1,
  }) async {
    try {
      final consumerKey = dotenv.env['USER_NAME'];
      final consumerSecret = dotenv.env['PASSWORD'];

      if (consumerKey == null || consumerSecret == null) {
        throw ServerException(
          message: AppStrings.apiConfigMissing,
          statusCode: 500,
        );
      }

      final basicAuth =
          'Basic ${base64Encode(utf8.encode('$consumerKey:$consumerSecret'))}';

      final dio = Dio();
      final response = await dio.get(
        '${AppConstants.baseUrl}${AppConstants.products}',
        queryParameters: {'search': query, 'per_page': perPage, 'page': page},
        options: Options(
          headers: {'Authorization': basicAuth, 'Accept': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((product) => Product.fromJson(product)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorSearchingProducts,
        statusCode: 500,
      );
    }
  }

  // ============================================================
  // GET FEATURED PRODUCTS
  // ============================================================
  Future<List<Product>> getFeaturedProducts({
    int perPage = 10,
    int page = 1,
  }) async {
    try {
      final consumerKey = dotenv.env['USER_NAME'];
      final consumerSecret = dotenv.env['PASSWORD'];

      if (consumerKey == null || consumerSecret == null) {
        throw ServerException(
          message: AppStrings.apiConfigMissing,
          statusCode: 500,
        );
      }

      final basicAuth =
          'Basic ${base64Encode(utf8.encode('$consumerKey:$consumerSecret'))}';

      final dio = Dio();
      final response = await dio.get(
        '${AppConstants.baseUrl}${AppConstants.products}',
        queryParameters: {'featured': true, 'per_page': perPage, 'page': page},
        options: Options(
          headers: {'Authorization': basicAuth, 'Accept': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((product) => Product.fromJson(product)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorLoadingFeaturedProducts,
        statusCode: 500,
      );
    }
  }
}
