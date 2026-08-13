import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import '../../config/api/api_end_point.dart';
import '../../utils/constants/app_string.dart';
import '../../utils/log/api_log.dart';
import '../storage/storage_services.dart';
import 'api_client.dart';
import 'api_response_model.dart';
import 'multipart_helper.dart';

class ApiService {
  static final Dio _dio = _getMyDio();

  /// ========== [ HTTP METHODS ] ========== ///
  static Future<ApiResponseModel> post(
    String url, {
    dynamic body,
    Map<String, String>? header,
  }) => _request(url, "POST", body: body, header: header);

  static Future<ApiResponseModel> get(
    String url, {
    Map<String, String>? header,
  }) => _request(url, "GET", header: header);

  static Future<ApiResponseModel> put(
    String url, {
    dynamic body,
    Map<String, String>? header,
  }) => _request(url, "PUT", body: body, header: header);

  static Future<ApiResponseModel> patch(
    String url, {
    dynamic body,
    Map<String, String>? header,
  }) => _request(url, "PATCH", body: body, header: header);

  static Future<ApiResponseModel> delete(
    String url, {
    dynamic body,
    Map<String, String>? header,
  }) => _request(url, "DELETE", body: body, header: header);

  static Future<ApiResponseModel> multipartImage(
      String url, {
        Map<String, String> header = const {},
        Map<dynamic, dynamic> body = const {},
        String method = "POST",
        List files = const [],
      }) async {
    FormData formData = FormData();

    for (var item in files) {
      String imageName = item['name'] ?? "image";
      String? imagePath = item['image'];
      if (imagePath != null && imagePath.isNotEmpty) {
        File file = File(imagePath);
        String extension = file.path.split('.').last.toLowerCase();
        String? mimeType = lookupMimeType(imagePath);
        formData.files.add(
          MapEntry(
            imageName,
            await MultipartFile.fromFile(
              imagePath,
              filename: "$imageName.$extension",
              contentType: mimeType != null
                  ? DioMediaType.parse(mimeType)
                  : DioMediaType.parse("image/jpeg"),
            ),
          ),
        );
      }
    }

    body.forEach((key, value) {
      if (key == "services" && value is List) {
        // Some backends prefer this format for multipart arrays:
        for (var id in value) {
          formData.fields.add(MapEntry("services[]", id.toString()));
          // OR try without brackets: MapEntry("services", id.toString())
        }
      } else if (value is List || value is Map) {
        formData.fields.add(MapEntry(key, jsonEncode(value)));
      } else {
        formData.fields.add(MapEntry(key, value.toString()));
      }
    });

    final headers = Map<String, String>.from(header);
    headers['Content-Type'] = 'multipart/form-data';

    return _request(url, method, body: formData, header: header);
  }

  static Future<ApiResponseModel> multipart(
    String url, {
    Map<String, String> header = const {},
    Map<String, dynamic> body = const {},
    String method = "POST",
    String imageName = 'image',
    String? imagePath,
  }) async {
    FormData formData = FormData();
    if (imagePath != null && imagePath.isNotEmpty) {
      File file = File(imagePath);
      String extension = file.path.split('.').last.toLowerCase();
      String? mimeType = lookupMimeType(imagePath);

      formData.files.add(
        MapEntry(
          imageName,
          await MultipartFile.fromFile(
            imagePath,
            filename: "$imageName.$extension",
            contentType:
                mimeType != null
                    ? DioMediaType.parse(mimeType)
                    : DioMediaType.parse("image/jpeg"),
          ),
        ),
      );
    }

    body.forEach((key, value) {
      formData.fields.add(MapEntry(key, value.toString()));
    });

    final Map<String, String> reqHeader = Map<String, String>.from(header);
    reqHeader['Content-Type'] = "multipart/form-data";

    return _request(url, method, body: formData, header: reqHeader);
  }

  /// ========== [ API REQUEST HANDLER ] ========== ///
  static Future<ApiResponseModel> _request(
    String url,
    String method, {
    dynamic body,
    Map<String, String>? header,
  }) async {
    try {
      final response = await _dio.request(
        url,
        data: body,
        options: Options(method: method, headers: header),
      );
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  static ApiResponseModel _handleResponse(Response response) {
    Map<String, dynamic>? dataMap;
    if (response.data is Map<String, dynamic>) {
      dataMap = response.data as Map<String, dynamic>;
    } else if (response.data is Map) {
      dataMap = Map<String, dynamic>.from(response.data);
    }

    if (response.statusCode == 201) {
      return ApiResponseModel(200, dataMap);
    }
    return ApiResponseModel(response.statusCode, dataMap);
  }

  static ApiResponseModel _handleError(dynamic error) {
    try {
      return _handleDioException(error);
    } catch (e) {
      return ApiResponseModel(500, {});
    }
  }

  static ApiResponseModel _handleDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return ApiResponseModel(408, {"message": AppString.requestTimeOut});

      case DioExceptionType.badResponse:
        Map<String, dynamic>? errData;
        if (error.response?.data is Map<String, dynamic>) {
          errData = error.response?.data as Map<String, dynamic>;
        } else if (error.response?.data is Map) {
          errData = Map<String, dynamic>.from(error.response?.data);
        } else if (error.response?.data != null) {
          errData = {"message": error.response?.data.toString()};
        }
        return ApiResponseModel(
          error.response?.statusCode,
          errData,
        );

      case DioExceptionType.connectionError:
        return ApiResponseModel(503, {
          "message": AppString.noInternetConnection,
        });

      default:
        return ApiResponseModel(400, {});
    }
  }
}

/// ========== [ DIO INSTANCE WITH INTERCEPTORS ] ========== ///
Dio _getMyDio() {
  Dio dio = Dio();

  dio.interceptors.add(apiLog());

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        options
          ..headers["Authorization"] ??= "Bearer ${LocalStorage.token}"
          ..headers["Content-Type"] ??= "application/json"
          ..connectTimeout = const Duration(seconds: 30)
          ..sendTimeout = const Duration(seconds: 30)
          ..receiveDataWhenStatusError = true
          ..responseType = ResponseType.json
          ..receiveTimeout = const Duration(seconds: 30)
          ..baseUrl =
              options.baseUrl.startsWith("http") ? "" : ApiEndPoint.baseUrl;
        handler.next(options);
      },
      onResponse: (response, handler) {
        handler.next(response);
      },
      onError: (error, handler) {
        handler.next(error);
      },
    ),
  );

  return dio;
}

/// ========== [ DIO API CLIENT BACKWARD COMPATIBILITY ADAPTER ] ========== ///
class DioApiClient implements ApiClient {
  final Dio? dio;
  DioApiClient({this.dio});

  @override
  Future<ApiResponseModel> get(
    String url, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) {
    return ApiService.get(url, header: headers);
  }

  @override
  Future<ApiResponseModel> post(
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) {
    return ApiService.post(url, body: body, header: headers);
  }

  @override
  Future<ApiResponseModel> put(
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) {
    return ApiService.put(url, body: body, header: headers);
  }

  @override
  Future<ApiResponseModel> patch(
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) {
    return ApiService.patch(url, body: body, header: headers);
  }

  @override
  Future<ApiResponseModel> delete(
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) {
    return ApiService.delete(url, body: body, header: headers);
  }

  @override
  Future<ApiResponseModel> multipart({
    required String url,
    List<MultipartFileItem> files = const [],
    Map<String, String> body = const {},
    String method = 'POST',
    Map<String, String>? headers,
  }) {
    return ApiService.multipart(
      url,
      header: headers ?? {},
      body: body,
      method: method,
    );
  }
}
