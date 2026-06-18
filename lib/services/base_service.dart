import 'package:dio/dio.dart';
import '../core/core.dart';

class BaseService {
  final String? apiUrl;
  late final Dio _dio;
  
  BaseService({this.apiUrl}) {
    _initDio();
  }

  void _initDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: apiUrl ?? '',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        validateStatus: (status) {
          return status != null && status < 500;
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          logger.d('🚀 Request: ${options.method} ${options.uri}');
          logger.d('📦 Headers: ${options.headers}');
          if (options.data != null) {
            logger.d('📝 Data: ${options.data}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          logger.d('✅ Response: ${response.statusCode} ${response.requestOptions.uri}');
          return handler.next(response);
        },
        onError: (error, handler) {
          logger.e('❌ Error: ${error.message}');
          if (error.response != null) {
            logger.e('📄 Response: ${error.response?.data}');
          }
          return handler.next(error);
        },
      ),
    );
  }

  // Generic GET request with error handling
  Future<Response> get(
    String endpoint, {
    String? token,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: _getOptions(token: token, options: options),
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.unknownError,
        statusCode: 500,
      );
    }
  }

  // Generic POST request with error handling
  Future<Response> post(
    String endpoint, {
    dynamic data,
    String? token,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    bool isMultipart = false,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: isMultipart ? FormData.fromMap(data ?? {}) : data,
        options: _getOptions(
          token: token,
          options: options,
          isMultipart: isMultipart,
        ),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.unknownError,
        statusCode: 500,
      );
    }
  }

  // Generic PUT request with error handling
  Future<Response> put(
    String endpoint, {
    dynamic data,
    String? token,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        options: _getOptions(token: token, options: options),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.unknownError,
        statusCode: 500,
      );
    }
  }

  // Generic DELETE request with error handling
  Future<Response> delete(
    String endpoint, {
    String? token,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        options: _getOptions(token: token, options: options),
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.unknownError,
        statusCode: 500,
      );
    }
  }

  // Generic PATCH request with error handling
  Future<Response> patch(
    String endpoint, {
    dynamic data,
    String? token,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.patch(
        endpoint,
        data: data,
        options: _getOptions(token: token, options: options),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.unknownError,
        statusCode: 500,
      );
    }
  }

  // Upload File
  Future<Response> uploadFile(
    String endpoint, {
    required String filePath,
    required String fieldName,
    Map<String, dynamic>? additionalData,
    String? token,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final formData = FormData();
      
      formData.files.add(
        MapEntry(
          fieldName,
          await MultipartFile.fromFile(
            filePath,
            filename: filePath.split('/').last,
          ),
        ),
      );
      
      if (additionalData != null) {
        additionalData.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }
      
      final response = await _dio.post(
        endpoint,
        data: formData,
        options: _getOptions(token: token, isMultipart: true),
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw UploadException(
        message: AppStrings.imageUploadError,
        statusCode: 500,
      );
    }
  }

  // Get Options
  Options _getOptions({
    String? token,
    Options? options,
    bool isMultipart = false,
  }) {
    final headers = <String, dynamic>{};
    
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    if (isMultipart) {
      headers['Content-Type'] = 'multipart/form-data';
    }
    
    return Options(
      headers: headers,
      method: options?.method,
      responseType: options?.responseType,
      extra: options?.extra,
      contentType: options?.contentType,
    );
  }

  // Get Dio instance
  Dio get dio => _dio;

  // Update base URL
  void setBaseUrl(String newBaseUrl) {
    _dio.options.baseUrl = newBaseUrl;
  }

  // Add interceptor
  void addInterceptor(Interceptor interceptor) {
    _dio.interceptors.add(interceptor);
  }
}