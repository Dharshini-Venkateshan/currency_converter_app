import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/currency_api_service.dart';
import '../models/currency_models.dart';

// Provider for the API service
final currencyApiServiceProvider = Provider<CurrencyApiService>((ref) {
  return CurrencyApiService();
});

// Provider for supported currencies
final supportedCurrenciesProvider = FutureProvider<List<String>>((ref) async {
  final service = ref.watch(currencyApiServiceProvider);
  final currencies = await service.getSupportedCurrencies();
  final list = currencies.keys.toList()..sort();
  return list;
});

// State notifier for currency conversion
class CurrencyConverterNotifier extends StateNotifier<ConversionState> {
  final CurrencyApiService _apiService;

  CurrencyConverterNotifier(this._apiService)
      : super(const ConversionState.initial());

  Future<void> convertCurrency({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
  }) async {
    if (amount <= 0) {
      state = const ConversionState.error('Please enter a valid amount');
      return;
    }

    if (fromCurrency == toCurrency) {
      state = ConversionState.success(
        ConversionResult(
          amount: amount,
          fromCurrency: fromCurrency,
          toCurrency: toCurrency,
          convertedAmount: amount,
          rate: 1.0,
        ),
      );
      return;
    }

    state = const ConversionState.loading();

    try {
      final ratesData = await _apiService.getLatestRates(fromCurrency);
      final rates = ratesData['rates'] as Map<String, dynamic>;
      
      if (!rates.containsKey(toCurrency)) {
        state = const ConversionState.error('Target currency not found');
        return;
      }

      final rate = (rates[toCurrency] as num).toDouble();
      final convertedAmount = amount * rate;

      state = ConversionState.success(
        ConversionResult(
          amount: amount,
          fromCurrency: fromCurrency,
          toCurrency: toCurrency,
          convertedAmount: convertedAmount,
          rate: rate,
        ),
      );
    } catch (e) {
      state = ConversionState.error('Error: ${e.toString()}');
    }
  }

  void reset() {
    state = const ConversionState.initial();
  }
}

// Provider for the converter notifier
final currencyConverterProvider =
    StateNotifierProvider<CurrencyConverterNotifier, ConversionState>((ref) {
  final service = ref.watch(currencyApiServiceProvider);
  return CurrencyConverterNotifier(service);
});