/// Model respons REST API nilai tukar mata uang (untuk fitur modul f_02_api).
class CurrencyRatesResponse {
  final String baseCode;
  final Map<String, double> rates;
  final DateTime fetchedAt;

  const CurrencyRatesResponse({
    required this.baseCode,
    required this.rates,
    required this.fetchedAt,
  });

  factory CurrencyRatesResponse.fromJson(Map<String, dynamic> json) {
    final rawRates = json['rates'] as Map<String, dynamic>? ?? {};
    final parsedRates = <String, double>{};
    for (final entry in rawRates.entries) {
      final value = double.tryParse(entry.value.toString());
      if (value != null) {
        parsedRates[entry.key] = value;
      }
    }

    return CurrencyRatesResponse(
      baseCode: json['base_code']?.toString() ?? 'IDR',
      rates: parsedRates,
      fetchedAt: DateTime.now(),
    );
  }
}
