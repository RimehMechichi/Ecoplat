import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../core/core.dart';
import '../core/constants/app_constants.dart';
import 'base_service.dart';
import '../features/customer_features/orders/models/order.dart';
import '../features/store_features/orders/models/order_entity.dart';

class OrdersService extends BaseService {
  OrdersService({required super.apiUrl});

  // GET ORDERS BY CUSTOMER ID
  Future<List<OrderModel>> getOrdersByCustomerId(int customerId) async {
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
        '${AppConstants.baseUrl}${AppConstants.orderCustomer}$customerId',
        options: Options(
          headers: {'Authorization': basicAuth, 'Accept': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        final List data = response.data;
        return data.map((e) => OrderModel.fromJson(e)).toList();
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
        message: AppStrings.errorLoadingOrders,
        statusCode: 500,
      );
    }
  }

  Future<OrderModel> getOrderById(int orderId) async {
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
        '${AppConstants.baseUrl}${AppConstants.orderById}/$orderId',
        options: Options(
          headers: {'Authorization': basicAuth, 'Accept': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        return OrderModel.fromJson(response.data);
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
        message: AppStrings.errorLoadingOrder,
        statusCode: 500,
      );
    }
  }

  // ADD ORDER
  Future<OrderModel> addOrder(OrderEntity orderData) async {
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
      final response = await dio.post(
        '${AppConstants.baseUrl}${AppConstants.orderCreate}',
        data: orderData.toJson(),
        options: Options(
          headers: {
            'Authorization': basicAuth,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 201) {
        return OrderModel.fromJson(response.data);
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
        message: AppStrings.errorCreatingOrder,
        statusCode: 500,
      );
    }
  }

  Future<OrderModel> cancelOrder(int orderId) async {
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
      final response = await dio.put(
        '${AppConstants.baseUrl}${AppConstants.orderUpdate}/$orderId',
        data: {'status': 'cancelled'},
        options: Options(
          headers: {
            'Authorization': basicAuth,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return OrderModel.fromJson(response.data);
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
        message: AppStrings.errorCancellingOrder,
        statusCode: 500,
      );
    }
  }
}