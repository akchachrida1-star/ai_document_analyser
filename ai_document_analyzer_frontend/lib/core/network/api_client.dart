import 'package:ai_document_analyzer/core/config/app_config.dart';
import 'package:dio/dio.dart';
import 'api_exception.dart';
/// Thrown whenever the API returns a non-2xx response.
/// Carries the HTTP status code and whatever `detail` FastAPI sent back,
/// so UI code can branch on statusCode (401, 403, 404, 422, ...) if needed.


class ApiClient {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl,
    ),
  );

  /// Set this after a successful login (AuthService does this for you).
  /// Cleared on logout.
  String? _accessToken;

  ApiClient() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_accessToken != null) {
            options.headers['Authorization'] = 'Bearer $_accessToken';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          return handler.next(_toApiException(error));
        },
      ),
    );
  }

  void setAccessToken(String? token) => _accessToken = token;

  DioException _toApiException(DioException error) {
    final response = error.response;
    String detail = error.message ?? 'Request failed';
    if (response?.data is Map && response!.data['detail'] != null) {
      detail = response.data['detail'].toString();
    }
    return DioException(
      requestOptions: error.requestOptions,
      response: error.response,
      type: error.type,
      error: ApiException(response?.statusCode ?? -1, detail),
    );
  }

  /// Unwraps a DioException down to the ApiException we attached above,
  /// so calling code can just do `on ApiException catch (e)`.
  static ApiException unwrap(Object error) {
    if (error is DioException && error.error is ApiException) {
      return error.error as ApiException;
    }
    return ApiException(-1, error.toString());
  }
}