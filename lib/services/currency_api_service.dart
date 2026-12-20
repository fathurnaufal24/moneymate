import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/exchange_rate_model.dart';

/// Layanan REST API eksternal untuk konversi kurs mata uang mahasiswa
/// (mengimplementasikan pola modul f_02_api menggunakan package `http`).
class CurrencyApiService {
  final http.Client _client;

  CurrencyApiService({http.Client? client}) : _client = client ?? http.Client();

  static final Uri _endpoint = Uri.parse('https://open.er-api.com/v6/latest/IDR');

  Future<CurrencyRatesResponse> fetchLatestRates() async {
    final response = await _client
        .get(_endpoint)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(
        'Server kurs mengembalikan status ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (decoded['result'] != 'success' && decoded['rates'] == null) {
      throw Exception('Format respons API kurs tidak valid.');
    }

    return CurrencyRatesResponse.fromJson(decoded);
  }
}
