import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import '../../config/api/api_end_point.dart';
import '../../config/route/app_routes.dart';
import '../../utils/app_snackbar.dart';
import '../../utils/constants/app_string.dart';
import '../../utils/log/api_log.dart';
import '../storage/storage_keys.dart';
import '../storage/storage_services.dart';
import 'api_client.dart';
import 'api_response_model.dart';
import 'multipart_helper.dart';

class ApiService {
  static final Dio _dio = _getMyDio();
  static bool _isHandlingSessionExpiration = false;
  static bool _isRefreshingToken = false;
  static final List<Completer<bool>> _refreshCompleters = [];

  /// Refresh Access Token API Call (auth/refresh-token)
  static Future<bool> tryRefreshAccessToken() async {
    final storedRefreshToken = LocalStorage.refreshToken;
    if (storedRefreshToken.isEmpty) {
      debugPrint('❌ Cannot refresh token: LocalStorage.refreshToken is empty!');
      return false;
    }

    if (_isRefreshingToken) {
      final completer = Completer<bool>();
      _refreshCompleters.add(completer);
      return completer.future;
    }

    _isRefreshingToken = true;

    try {
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: ApiEndPoint.baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $storedRefreshToken',
          },
        ),
      );

      debugPrint('🔄 Attempting to refresh access token with auth/refresh-token...');

      final response = await refreshDio.post(
        ApiEndPoint.refreshToken,
        data: {
          'refreshToken': storedRefreshToken,
          'token': storedRefreshToken,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> dataMap =
            response.data is Map ? Map<String, dynamic>.from(response.data) : {};

        String? newAccessToken;
        String? newRefreshToken;

        if (dataMap['data'] is Map) {
          final d = dataMap['data'];
          newAccessToken = d['accessToken']?.toString() ?? d['token']?.toString();
          newRefreshToken = d['refreshToken']?.toString();
        }
        newAccessToken ??=
            dataMap['accessToken']?.toString() ?? dataMap['token']?.toString();
        newRefreshToken ??= dataMap['refreshToken']?.toString();

        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          LocalStorage.token = newAccessToken;
          await LocalStorage.setString(LocalStorageKeys.token, newAccessToken);

          if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
            LocalStorage.refreshToken = newRefreshToken;
            await LocalStorage.setString(
                LocalStorageKeys.refreshToken, newRefreshToken);
          }

          debugPrint('✅ Access Token refreshed successfully: $newAccessToken');

          for (var completer in _refreshCompleters) {
            if (!completer.isCompleted) completer.complete(true);
          }
          _refreshCompleters.clear();
          return true;
        }
      }
    } catch (e, s) {
      debugPrint('❌ refreshAccessToken error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      _isRefreshingToken = false;
    }

    for (var completer in _refreshCompleters) {
      if (!completer.isCompleted) completer.complete(false);
    }
    _refreshCompleters.clear();
    return false;
  }

  /// Global Session Expiration & Token Removal Handler
  static void handleSessionExpired([String? customMessage]) {
    if (_isHandlingSessionExpiration) return;
    _isHandlingSessionExpiration = true;

    // 1. Remove all token & user storage data
    LocalStorage.removeAllPrefData();

    // 2. Display notification & redirect to onboarding screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppSnackbar.error(
        title: "Session Expired",
        message: customMessage ??
            "Your session has expired. Please log in again to continue.",
      );
      Get.offAllNamed(AppRoutes.onboarding);

      Future.delayed(const Duration(seconds: 2), () {
        _isHandlingSessionExpiration = false;
      });
    });
  }

  static bool isSessionExpiredPayload(dynamic data) {
    if (data is Map) {
      final msg = data['message']?.toString().toLowerCase() ?? '';
      if (msg.contains('session expired') ||
          msg.contains('jwt expired') ||
          msg == 'unauthorized') {
        return true;
      }
      final errMsgs = data['errorMessages'];
      if (errMsgs is List) {
        for (var err in errMsgs) {
          if (err is Map) {
            final m = err['message']?.toString().toLowerCase() ?? '';
            if (m.contains('session expired') ||
                m.contains('log in again') ||
                m.contains('jwt expired')) {
              return true;
            }
          }
        }
      }
    }
    return false;
  }

  static String? extractErrorMessage(dynamic data) {
    if (data is Map) {
      final errMsgs = data['errorMessages'];
      if (errMsgs is List && errMsgs.isNotEmpty && errMsgs.first is Map) {
        final m = errMsgs.first['message']?.toString();
        if (m != null && m.isNotEmpty) return m;
      }
      final msg = data['message']?.toString();
      if (msg != null && msg.isNotEmpty && msg != 'Session Expired') return msg;
    }
    return null;
  }

  /// ========== [ HTTP METHODS ] ========== ///
  static Future<ApiResponseModel> post(
    String url, {
    dynamic body,
    Map<String, String>? header,
  }) =>
      _request(url, "POST", body: body, header: header);

  static Future<ApiResponseModel> get(
    String url, {
    Map<String, String>? header,
  }) =>
      _request(url, "GET", header: header);

  static Future<ApiResponseModel> put(
    String url, {
    dynamic body,
    Map<String, String>? header,
  }) =>
      _request(url, "PUT", body: body, header: header);

  static Future<ApiResponseModel> patch(
    String url, {
    dynamic body,
    Map<String, String>? header,
  }) =>
      _request(url, "PATCH", body: body, header: header);

  static Future<ApiResponseModel> delete(
    String url, {
    dynamic body,
    Map<String, String>? header,
  }) =>
      _request(url, "DELETE", body: body, header: header);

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
        for (var id in value) {
          formData.fields.add(MapEntry("services[]", id.toString()));
        }
      } else if (value is List || value is Map) {
        formData.fields.add(MapEntry(key, jsonEncode(value)));
      } else {
        formData.fields.add(MapEntry(key, value.toString()));
      }
    });

    final headers = Map<String, String>.from(header);
    headers.remove('Content-Type');
    headers.remove('content-type');

    return _request(url, method, body: formData, header: headers);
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
            contentType: mimeType != null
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
        options.headers["Authorization"] ??= "Bearer ${LocalStorage.token}";
        if (options.data is FormData) {
          options.headers.remove("Content-Type");
          options.headers.remove("content-type");
        } else {
          options.headers["Content-Type"] ??= "application/json";
        }
        options
          ..connectTimeout = const Duration(seconds: 30)
          ..sendTimeout = const Duration(seconds: 30)
          ..receiveDataWhenStatusError = true
          ..responseType = ResponseType.json
          ..receiveTimeout = const Duration(seconds: 30)
          ..baseUrl =
              options.baseUrl.startsWith("http") ? "" : ApiEndPoint.baseUrl;
        handler.next(options);
      },
      onResponse: (response, handler) async {
        if (response.statusCode == 401 ||
            ApiService.isSessionExpiredPayload(response.data)) {
          if (!response.requestOptions.path.contains(ApiEndPoint.refreshToken) &&
              !response.requestOptions.path.contains(ApiEndPoint.signIn)) {
            final refreshed = await ApiService.tryRefreshAccessToken();
            if (refreshed) {
              try {
                final requestOptions = response.requestOptions;
                requestOptions.headers['Authorization'] =
                    'Bearer ${LocalStorage.token}';
                final retryResponse = await dio.fetch(requestOptions);
                return handler.resolve(retryResponse);
              } catch (_) {}
            }
          }
          ApiService.handleSessionExpired(
              ApiService.extractErrorMessage(response.data));
          return;
        }
        handler.next(response);
      },
      onError: (error, handler) async {
        final res = error.response;
        if (res != null &&
            (res.statusCode == 401 ||
                ApiService.isSessionExpiredPayload(res.data))) {
          if (!error.requestOptions.path.contains(ApiEndPoint.refreshToken) &&
              !error.requestOptions.path.contains(ApiEndPoint.signIn)) {
            final refreshed = await ApiService.tryRefreshAccessToken();
            if (refreshed) {
              try {
                final requestOptions = error.requestOptions;
                requestOptions.headers['Authorization'] =
                    'Bearer ${LocalStorage.token}';
                final retryResponse = await dio.fetch(requestOptions);
                return handler.resolve(retryResponse);
              } catch (_) {}
            }
          }
          ApiService.handleSessionExpired(
              ApiService.extractErrorMessage(res.data));
          return;
        }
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
