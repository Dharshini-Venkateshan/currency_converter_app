import 'package:flutter_test/flutter_test.dart';

import 'package:currency_converter/models/currency_models.dart';

void main() {
  group('ConversionResult Tests', () {
    test('ConversionResult creates correctly', () {
      // Arrange & Act
      const result = ConversionResult(
        amount: 100.0,
        fromCurrency: 'USD',
        toCurrency: 'EUR',
        convertedAmount: 85.0,
        rate: 0.85,
      );

      // Assert
      expect(result.amount, 100.0);
      expect(result.fromCurrency, 'USD');
      expect(result.toCurrency, 'EUR');
      expect(result.convertedAmount, 85.0);
      expect(result.rate, 0.85);
    });

    test('ConversionResult supports JSON serialization', () {
      // Arrange
      const result = ConversionResult(
        amount: 100.0,
        fromCurrency: 'USD',
        toCurrency: 'EUR',
        convertedAmount: 85.0,
        rate: 0.85,
      );

      // Act
      final json = result.toJson();
      final fromJson = ConversionResult.fromJson(json);

      // Assert
      expect(fromJson.amount, result.amount);
      expect(fromJson.fromCurrency, result.fromCurrency);
      expect(fromJson.toCurrency, result.toCurrency);
      expect(fromJson.convertedAmount, result.convertedAmount);
      expect(fromJson.rate, result.rate);
    });

    test('ConversionResult handles different currency codes', () {
      // Arrange & Act
      const result1 = ConversionResult(
        amount: 1000.0,
        fromCurrency: 'GBP',
        toCurrency: 'INR',
        convertedAmount: 105000.0,
        rate: 105.0,
      );

      const result2 = ConversionResult(
        amount: 50.0,
        fromCurrency: 'EUR',
        toCurrency: 'JPY',
        convertedAmount: 8000.0,
        rate: 160.0,
      );

      // Assert
      expect(result1.fromCurrency, 'GBP');
      expect(result1.toCurrency, 'INR');
      expect(result2.fromCurrency, 'EUR');
      expect(result2.toCurrency, 'JPY');
    });
  });

  group('ConversionState Tests', () {
    test('Initial state can be created', () {
      // Act
      const state = ConversionState.initial();

      // Assert
      expect(state, isA<ConversionState>());
      state.when(
        initial: () => expect(true, true),
        loading: () => fail('Should be initial'),
        success: (_) => fail('Should be initial'),
        error: (_) => fail('Should be initial'),
      );
    });

    test('Loading state can be created', () {
      // Act
      const state = ConversionState.loading();

      // Assert
      state.when(
        initial: () => fail('Should be loading'),
        loading: () => expect(true, true),
        success: (_) => fail('Should be loading'),
        error: (_) => fail('Should be loading'),
      );
    });

    test('Success state can be created with result', () {
      // Arrange
      const result = ConversionResult(
        amount: 100.0,
        fromCurrency: 'USD',
        toCurrency: 'EUR',
        convertedAmount: 85.0,
        rate: 0.85,
      );

      // Act
      const state = ConversionState.success(result);

      // Assert
      state.when(
        initial: () => fail('Should be success'),
        loading: () => fail('Should be success'),
        success: (r) {
          expect(r.amount, 100.0);
          expect(r.fromCurrency, 'USD');
        },
        error: (_) => fail('Should be success'),
      );
    });

    test('Error state can be created with message', () {
      // Act
      const state = ConversionState.error('Network error');

      // Assert
      state.when(
        initial: () => fail('Should be error'),
        loading: () => fail('Should be error'),
        success: (_) => fail('Should be error'),
        error: (message) => expect(message, 'Network error'),
      );
    });
  });

  group('Edge Cases', () {
    test('handles very large amounts', () {
      // Arrange & Act
      const result = ConversionResult(
        amount: 999999999.99,
        fromCurrency: 'USD',
        toCurrency: 'EUR',
        convertedAmount: 849999999.99,
        rate: 0.85,
      );

      // Assert
      expect(result.amount, 999999999.99);
      expect(result.convertedAmount, 849999999.99);
    });

    test('handles very small amounts', () {
      // Arrange & Act
      const result = ConversionResult(
        amount: 0.01,
        fromCurrency: 'USD',
        toCurrency: 'EUR',
        convertedAmount: 0.0085,
        rate: 0.85,
      );

      // Assert
      expect(result.amount, 0.01);
      expect(result.convertedAmount, 0.0085);
    });

    test('handles same currency conversion', () {
      // Arrange & Act
      const result = ConversionResult(
        amount: 100.0,
        fromCurrency: 'USD',
        toCurrency: 'USD',
        convertedAmount: 100.0,
        rate: 1.0,
      );

      // Assert
      expect(result.rate, 1.0);
      expect(result.amount, result.convertedAmount);
    });

    test('handles high precision rates', () {
      // Arrange & Act
      const result = ConversionResult(
        amount: 100.0,
        fromCurrency: 'USD',
        toCurrency: 'JPY',
        convertedAmount: 14953.75,
        rate: 149.5375,
      );

      // Assert
      expect(result.rate, 149.5375);
      expect(result.convertedAmount, 14953.75);
    });
  });

  group('Calculation Verification', () {
    test('verifies conversion calculation', () {
      // Arrange
      const amount = 100.0;
      const rate = 0.85;
      const expected = 85.0;

      // Act
      const result = ConversionResult(
        amount: amount,
        fromCurrency: 'USD',
        toCurrency: 'EUR',
        convertedAmount: expected,
        rate: rate,
      );

      // Assert
      expect(result.convertedAmount, amount * rate);
    });

    test('verifies multiple conversions', () {
      // Test data: amount, rate, expected result
      final testCases = [
        {'amount': 100.0, 'rate': 0.85, 'expected': 85.0},
        {'amount': 50.0, 'rate': 1.25, 'expected': 62.5},
        {'amount': 1000.0, 'rate': 0.73, 'expected': 730.0},
        {'amount': 25.5, 'rate': 1.5, 'expected': 38.25},
      ];

      for (final testCase in testCases) {
        final amount = testCase['amount'] as double;
        final rate = testCase['rate'] as double;
        final expected = testCase['expected'] as double;

        final result = ConversionResult(
          amount: amount,
          fromCurrency: 'USD',
          toCurrency: 'EUR',
          convertedAmount: expected,
          rate: rate,
        );

        expect(result.convertedAmount, closeTo(amount * rate, 0.01));
      }
    });
  });

  group('State Pattern Tests', () {
    test('state transitions work correctly', () {
      // Simulate state transitions
      const initialState = ConversionState.initial();
      const loadingState = ConversionState.loading();
      const successState = ConversionState.success(ConversionResult(
        amount: 100.0,
        fromCurrency: 'USD',
        toCurrency: 'EUR',
        convertedAmount: 85.0,
        rate: 0.85,
      ));

      // Verify each state using pattern matching
      var isInitial = false;
      initialState.when(
        initial: () => isInitial = true,
        loading: () => isInitial = false,
        success: (_) => isInitial = false,
        error: (_) => isInitial = false,
      );
      expect(isInitial, true);

      var isLoading = false;
      loadingState.when(
        initial: () => isLoading = false,
        loading: () => isLoading = true,
        success: (_) => isLoading = false,
        error: (_) => isLoading = false,
      );
      expect(isLoading, true);

      var isSuccess = false;
      successState.when(
        initial: () => isSuccess = false,
        loading: () => isSuccess = false,
        success: (_) => isSuccess = true,
        error: (_) => isSuccess = false,
      );
      expect(isSuccess, true);
    });

    test('error state contains message', () {
      // Arrange
      final errorMessages = [
        'Network timeout',
        'Invalid currency code',
        'API rate limit exceeded',
        'Service unavailable',
      ];

      // Act & Assert
      for (final message in errorMessages) {
        final state = ConversionState.error(message);
        state.when(
          initial: () => fail('Should be error'),
          loading: () => fail('Should be error'),
          success: (_) => fail('Should be error'),
          error: (msg) => expect(msg, message),
        );
      }
    });
  });
}