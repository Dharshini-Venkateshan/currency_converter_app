import 'package:freezed_annotation/freezed_annotation.dart';

part 'currency_models.freezed.dart';
part 'currency_models.g.dart';

@freezed
class ConversionResult with _$ConversionResult {
  const factory ConversionResult({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
    required double convertedAmount,
    required double rate,
  }) = _ConversionResult;

  factory ConversionResult.fromJson(Map<String, dynamic> json) =>
      _$ConversionResultFromJson(json);
}

@freezed
class ConversionState with _$ConversionState {
  const factory ConversionState.initial() = _Initial;
  const factory ConversionState.loading() = _Loading;
  const factory ConversionState.success(ConversionResult result) = _Success;
  const factory ConversionState.error(String message) = _Error;
}