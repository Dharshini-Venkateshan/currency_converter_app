import 'package:dio/dio.dart';
import 'package:retry/retry.dart';

/// This is a simplified service since we're using a real API
/// In production, you'd use the generated OpenAPI client
class CurrencyApiService {
  final Dio _dio;
  static const String baseUrl = 'https://open.er-api.com/v6';

  CurrencyApiService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ));

  /// Fetch latest exchange rates for a base currency
  Future<Map<String, dynamic>> getLatestRates(String baseCurrency) async {
    return retry(
      () async {
        try {
          final response = await _dio.get('/latest/$baseCurrency');
          
          if (response.statusCode == 200) {
            return response.data as Map<String, dynamic>;
          } else {
            throw DioException(
              requestOptions: response.requestOptions,
              response: response,
              type: DioExceptionType.badResponse,
              message: 'Failed to fetch rates: ${response.statusCode}',
            );
          }
        } on DioException catch (e) {
          if (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout) {
            throw Exception('Connection timeout. Please try again.');
          } else if (e.response?.statusCode == 503) {
            throw Exception('Service temporarily unavailable');
          }
          rethrow;
        }
      },
      retryIf: (e) => e is DioException && e.response?.statusCode == 503,
      maxAttempts: 3,
    );
  }

  /// Get list of supported currencies
  Future<Map<String, String>> getSupportedCurrencies() async {
    return retry(
      () async {
        try {
          final response = await _dio.get('/latest/USD');
          
          if (response.statusCode == 200) {
            final data = response.data as Map<String, dynamic>;
            final rates = data['rates'] as Map<String, dynamic>;
            
            // Return currencies with their codes
            return rates.map((key, value) => MapEntry(key, key));
          } else {
            throw Exception('Failed to fetch currencies');
          }
        } catch (e) {
          throw Exception('Error fetching currencies: $e');
        }
      },
      maxAttempts: 3,
    );
  }

  /// Convert currency
  Future<double> convertCurrency({
    required String from,
    required String to,
    required double amount,
  }) async {
    final ratesData = await getLatestRates(from);
    final rates = ratesData['rates'] as Map<String, dynamic>;
    
    if (!rates.containsKey(to)) {
      throw Exception('Currency $to not found');
    }
    
    final rate = (rates[to] as num).toDouble();
    return amount * rate;
  }
}