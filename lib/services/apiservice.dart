// services/api_service.dart
import 'package:dio/dio.dart';
import 'package:intisave/services/conexion.dart';

class ApiService {
  static const String _baseUrl = "http://192.168.18.29:8000"; 

  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        "Content-Type": "application/json",
      },
    ));

    // Opcional: interceptor para logs o tokens
    _dio.interceptors.add(LogInterceptor(responseBody: true, requestBody: true));
  }

  Future<TransactionResponse> procesarTransaccion(String texto) async {
    print("l");
    try {
      final input = TransactionInput(texto: texto);

      final response = await _dio.post(
        "/api/procesar-transaccion",
        data: input.toJson(),
      );

      if (response.statusCode == 200) {
        return TransactionResponse.fromJson(response.data);
      } else {
        throw _handleError(response);
      }
    } on DioException catch (e) {
      print("hols");
      print(e);
      throw _handleDioError(e);
    }
  }

  // Manejo bonito de errores del backend
  String _handleError(Response response) {
    final detail = response.data["detail"] ?? "Error desconocido";
    switch (response.statusCode) {
      case 400:
        return detail; // Ej: "No se pudo detectar un monto válido..."
      case 422:
        return "Datos inválidos: $detail";
      case 500:
        return "Error del servidor: $detail";
      default:
        return "Error ${response.statusCode}";
    }
  }

  String _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return "Tiempo de espera agotado. Revisa tu conexión.";
    }
    if (e.type == DioExceptionType.badResponse) {
      return _handleError(e.response!);
    }
    return "Error de red. Intenta de nuevo.";
  }
}