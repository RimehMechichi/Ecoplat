import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../core/core.dart';
import 'base_service.dart';
import '../features/customer_features/stores/models/store.dart';
import '../features/store_features/orders/models/response_geo.dart';

class StoreService extends BaseService {
  StoreService({required super.apiUrl});

  Future<List<Store>> getStores({int perPage = 20, int page = 1}) async {
    try {
      final response = await get(
        '/stores',
        queryParameters: {'per_page': perPage, 'page': page},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((store) => Store.fromJson(store)).toList();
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
        message: AppStrings.errorLoadingStores,
        statusCode: 500,
      );
    }
  }

  Future<Store> getStoreById(int storeId) async {
    try {
      final response = await get('/stores/$storeId');
      logger.d("load Store response by id:: ${response.data}");
      if (response.statusCode == 200) {
        return Store.fromJson(response.data);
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
        message: AppStrings.errorLoadingStore,
        statusCode: 500,
      );
    }
  }

  Future<Store> updateStore(
    int storeId,
    Map<String, dynamic> updateData,
    String token,
  ) async {
    try {
      logger.d("STORE ID :: $storeId");
      final Map<String, dynamic> body = Map.from(updateData);

      if (updateData.containsKey('street_1') ||
          updateData.containsKey('city')) {
        body['address'] = {
          "street_1": updateData["street_1"] ?? "",
          "street_2": updateData["street_2"] ?? "",
          "city": updateData["city"] ?? "",
          "zip": updateData["zip"] ?? "",
          "country": updateData["country"] ?? "TN",
          "state": updateData["state"] ?? "",
        };
      }

      logger.d("➡️ Updating store $storeId with data: $body");

      final response = await post(
        'https://ecoplat.tn/wp-json/dokan/v1/stores/$storeId',
        data: body,
        token: token,
      );

      logger.d("⬅️ Response status: ${response.statusCode}");
      logger.d("⬅️ Response body: ${response.data}");

      if (response.statusCode == 200) {
        logger.d("✅ Store updated successfully");
        return Store.fromJson(response.data);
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
        message: AppStrings.errorUpdatingStore,
        statusCode: 500,
      );
    }
  }

  Future<List<Store>> getStoresByCategory(
    int categoryId, {
    int perPage = 20,
  }) async {
    try {
      final response = await get(
        '/stores',
        queryParameters: {'category': categoryId, 'per_page': perPage},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((store) => Store.fromJson(store)).toList();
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
        message: AppStrings.errorLoadingStoresByCategory,
        statusCode: 500,
      );
    }
  }

  Future<ResponseGeo?> getCoordinates({
    required String street1,
    String? street2,
    required String city,
    required String state,
    required String country,
    required String zip,
  }) async {
    try {
      final apiKey = dotenv.env['API_KEY_GEO'];
      final street = (street2 != null && street2.isNotEmpty)
          ? "$street1 $street2"
          : street1;

      final params = {
        'street': street,
        'city': city,
        'state': state,
        'country': country,
        'postalcode': zip,
        'api_key': apiKey ?? '',
      };
      params.removeWhere((key, value) => value.isEmpty);

      final dio = Dio();
      final response = await dio.get(
        'https://geocode.maps.co/search',
        queryParameters: params,
      );
      logger.d("Response get coordinates from geo key ${response.data}");

      if (response.statusCode == 200) {
        final data = response.data;
        if (data.isNotEmpty) return ResponseGeo.fromJson(data[0]);
      }
    } catch (e) {
      logger.e("Error while fetching coordinates: $e");
    }
    return null;
  }

  // ── Upload image to WordPress media library ────────────────────────────────
  // Named `uploadMedia` to avoid clashing with BaseService.uploadFile.

  /// Uploads [file] to `/wp/v2/media` and returns the new media item's ID.
  Future<int> uploadMedia({
    required File file,
    required String authToken,
    String altText = '',
    String caption = '',
  }) async {
    try {
      final fileName = file.path.split('/').last;
      final extension = fileName.split('.').last.toLowerCase();

      const mimeMap = {
        'jpg': 'jpeg',
        'jpeg': 'jpeg',
        'png': 'png',
        'gif': 'gif',
        'webp': 'webp',
      };
      final mimeSubtype = mimeMap[extension] ?? 'jpeg';

      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
          // Dio infers content-type from the file; pass it explicitly to be safe.
          contentType: DioMediaType('image', mimeSubtype),
        ),
        'alt_text': altText,
        'caption': caption,
      });

      // Use the inherited `post` helper so the BaseService interceptors fire.
      final response = await post(
        'https://ecoplat.tn/wp-json/wp/v2/media',
        data: formData,
        token: authToken,
        options: Options(
          headers: {
            'Content-Disposition': 'attachment; filename="$fileName"',
          },
        ),
      );

      logger.d("📤 Media upload response: ${response.data}");

      if (response.statusCode == 201) {
        final mediaId = response.data['id'] as int;
        logger.d("✅ Uploaded media ID: $mediaId");
        return mediaId;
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
        message: 'Failed to upload image: $e',
        statusCode: 500,
      );
    }
  }
}