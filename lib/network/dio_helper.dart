import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// خدمة إدارة طلبات API باستخدام Dio
class DioHelper {
  //  المتغيرات

  static Dio? _dio;
  static final String _baseUrl = 'https://www.goldapi.io/api/price/';
  static final String _apiKey = 'goldapi-ef19d497803efcf3df7855fb65a8da45-io';

  // ✅ إضافة Interceptor للطباعة
  static final _logInterceptor = LogInterceptor(
    request: true,
    requestBody: true,
    responseBody: true,
    requestHeader: true,
    responseHeader: true,
    logPrint: (object) {
      if (kDebugMode) {
        print(object);
      }
    },
  );

  //  التهيئة

  /// تهيئة Dio مع الإعدادات الأساسية
  static void init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        receiveDataWhenStatusError: true,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        contentType: 'application/json',
        responseType: ResponseType.json,
      ),
    );

    _dio?.interceptors.add(_logInterceptor);

    _dio?.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // إضافة الـ Headers تلقائياً لكل طلب
          options.headers['x-access-token'] = _apiKey;
          options.headers['Accept'] = 'application/json';
          return handler.next(options);
        },
        onResponse: (response, handler) {
          return handler.next(response);
        },
        onError: (error, handler) {
          return handler.next(error);
        },
      ),
    );
  }

  
  //  دوال GET
  

  /// إرسال طلب GET
  static Future<Response> getData(String url) async {
    try {
      _ensureDioInitialized();

      final response = await _dio!.get(url);
      return response;
    } catch (e) {
      print('❌ خطأ في طلب GET: $e');
      rethrow;
    }
  }

  static Future<Response> getDataWithParams(
    String url, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      _ensureDioInitialized();

      final response = await _dio!.get(
        url,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      print('❌ خطأ في طلب GET مع معاملات: $e');
      rethrow;
    }
  }

  /// إرسال طلب POST
  static Future<Response> postData(
    String url, {
    dynamic data,
    Map<String, String>? headers,
  }) async {
    try {
      _ensureDioInitialized();

      final response = await _dio!.post(
        url,
        data: data,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      print('❌ خطأ في طلب POST: $e');
      rethrow;
    }
  }


  /// إرسال طلب PUT
  static Future<Response> putData(
    String url, {
    dynamic data,
    Map<String, String>? headers,
  }) async {
    try {
      _ensureDioInitialized();

      final response = await _dio!.put(
        url,
        data: data,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      print('❌ خطأ في طلب PUT: $e');
      rethrow;
    }
  }


  /// إرسال طلب DELETE
  static Future<Response> deleteData(
    String url, {
    dynamic data,
    Map<String, String>? headers,
  }) async {
    try {
      _ensureDioInitialized();

      final response = await _dio!.delete(
        url,
        data: data,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      print('❌ خطأ في طلب DELETE: $e');
      rethrow;
    }
  }

  //  دوال مساعدة

  /// التأكد من تهيئة Dio
  static void _ensureDioInitialized() {
    if (_dio == null) {
      throw Exception(
        '❌ Dio لم يتم تهيئته. قم باستدعاء DioHelper.init() أولاً',
      );
    }
  }

  static Dio? get dio => _dio;

  /// تحديث الـ Token
  static void updateToken(String newToken) {
    _dio?.options.headers['x-access-token'] = newToken;
    print('✅ تم تحديث الـ Token');
  }

  static void addInterceptor(Interceptor interceptor) {
    _dio?.interceptors.add(interceptor);
  }

  static void clearInterceptors() {
    _dio?.interceptors.clear();
  }

  // ============================================================
  //  معالجة الأخطاء المخصصة
  // ============================================================

  /// الحصول على رسالة خطأ مفهومة
  static String getErrorMessage(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return '⏰ انتهت مهلة الاتصال';
        case DioExceptionType.sendTimeout:
          return '⏰ انتهت مهلة الإرسال';
        case DioExceptionType.receiveTimeout:
          return '⏰ انتهت مهلة الاستقبال';
        case DioExceptionType.badResponse:
          return _handleBadResponse(error.response);
        case DioExceptionType.cancel:
          return '🛑 تم إلغاء الطلب';
        case DioExceptionType.connectionError:
          return '📡 لا يوجد اتصال بالإنترنت';
        default:
          return '❌ خطأ غير معروف: ${error.message}';
      }
    }
    return '❌ خطأ: $error';
  }

  /// معالجة الاستجابة الخاطئة
  static String _handleBadResponse(Response? response) {
    if (response == null) return '❌ استجابة فارغة';

    switch (response.statusCode) {
      case 400:
        return '❌ طلب غير صحيح (400)';
      case 401:
        return '❌ غير مصرح (401) - تحقق من الـ Token';
      case 403:
        return '❌ ممنوع (403) - ليس لديك صلاحية';
      case 404:
        return '❌ غير موجود (404) - الرابط غير صحيح';
      case 429:
        return '⚠️ تم تجاوز عدد الطلبات المسموح (429)';
      case 500:
        return '⚠️ خطأ في الخادم (500)';
      default:
        return '❌ خطأ ${response.statusCode}: ${response.statusMessage}';
    }
  }
}

//  Extensions لتسهيل استخدام الـ Response

extension ResponseExtension on Response {
  /// التحقق من نجاح الطلب
  bool get isSuccess =>
      statusCode != null && statusCode! >= 200 && statusCode! < 300;

  /// الحصول على البيانات مع تحويل نوعها
  T? getData<T>() {
    return data as T?;
  }

  /// الحصول على رسالة الخطأ
  String? getErrorMessage() {
    if (isSuccess) return null;
    return data?['message'] ?? data?['error'] ?? 'حدث خطأ غير معروف';
  }
}
