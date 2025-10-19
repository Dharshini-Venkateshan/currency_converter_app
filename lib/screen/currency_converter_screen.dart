import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/currency_providers.dart';
import '../models/currency_models.dart';

class CurrencyConverterScreen extends ConsumerStatefulWidget {
  const CurrencyConverterScreen({super.key});

  @override
  ConsumerState<CurrencyConverterScreen> createState() =>
      _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState
    extends ConsumerState<CurrencyConverterScreen> {
  final TextEditingController _amountController = TextEditingController();
  String _fromCurrency = 'USD';
  String _toCurrency = 'EUR';

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _convert() {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    ref.read(currencyConverterProvider.notifier).convertCurrency(
          amount: amount,
          fromCurrency: _fromCurrency,
          toCurrency: _toCurrency,
        );
  }

  void _swapCurrencies() {
    setState(() {
      final temp = _fromCurrency;
      _fromCurrency = _toCurrency;
      _toCurrency = temp;
    });
    ref.read(currencyConverterProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final currenciesAsync = ref.watch(supportedCurrenciesProvider);
    final conversionState = ref.watch(currencyConverterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Currency Converter'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: currenciesAsync.when(
        data: (currencies) => _buildContent(context, currencies, conversionState),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading currencies:\n${error.toString()}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(supportedCurrenciesProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<String> currencies,
    ConversionState state,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          
          // Amount Input
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.attach_money),
            ),
            onSubmitted: (_) => _convert(),
          ),
          
          const SizedBox(height: 24),
          
          // From Currency
          _buildCurrencyDropdown(
            label: 'From',
            value: _fromCurrency,
            currencies: currencies,
            onChanged: (value) {
              setState(() => _fromCurrency = value!);
              ref.read(currencyConverterProvider.notifier).reset();
            },
          ),
          
          const SizedBox(height: 16),
          
          // Swap Button
          Center(
            child: IconButton(
              onPressed: _swapCurrencies,
              icon: const Icon(Icons.swap_vert, size: 32),
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // To Currency
          _buildCurrencyDropdown(
            label: 'To',
            value: _toCurrency,
            currencies: currencies,
            onChanged: (value) {
              setState(() => _toCurrency = value!);
              ref.read(currencyConverterProvider.notifier).reset();
            },
          ),
          
          const SizedBox(height: 32),
          
          // Convert Button
          FilledButton(
            onPressed: _convert,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Convert',
              style: TextStyle(fontSize: 18),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Result Card
          _buildResultCard(state),
        ],
      ),
    );
  }

  Widget _buildCurrencyDropdown({
    required String label,
    required String value,
    required List<String> currencies,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      key: ValueKey('${label}_$value'), // Use key to force rebuild when value changes
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        prefixIcon: const Icon(Icons.flag),
      ),
      items: currencies.map((currency) {
        return DropdownMenuItem(
          value: currency,
          child: Text(currency),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildResultCard(ConversionState state) {
    return state.when(
      initial: () => const SizedBox.shrink(),
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      success: (result) => Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                '${result.amount.toStringAsFixed(2)} ${result.fromCurrency}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              const Icon(Icons.arrow_downward),
              const SizedBox(height: 8),
              Text(
                '${result.convertedAmount.toStringAsFixed(2)} ${result.toCurrency}',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Exchange Rate: 1 ${result.fromCurrency} = ${result.rate.toStringAsFixed(4)} ${result.toCurrency}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      error: (message) => Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Icon(Icons.error, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                message,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}