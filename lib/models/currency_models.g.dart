// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'currency_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ConversionResultImpl _$$ConversionResultImplFromJson(
        Map<String, dynamic> json) =>
    _$ConversionResultImpl(
      amount: (json['amount'] as num).toDouble(),
      fromCurrency: json['fromCurrency'] as String,
      toCurrency: json['toCurrency'] as String,
      convertedAmount: (json['convertedAmount'] as num).toDouble(),
      rate: (json['rate'] as num).toDouble(),
    );

Map<String, dynamic> _$$ConversionResultImplToJson(
        _$ConversionResultImpl instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'fromCurrency': instance.fromCurrency,
      'toCurrency': instance.toCurrency,
      'convertedAmount': instance.convertedAmount,
      'rate': instance.rate,
    };
