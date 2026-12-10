import 'package:dio/dio.dart';

class CurrencyApiService {
  CurrencyApiService() : _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 7),
    receiveTimeout: const Duration(seconds: 7),
  ));

  final Dio _dio;

  Future<double> egpRateFor(String currencyCode) async {
    if (currencyCode == 'EGP') return 1;
    final response = await _dio.get<Map<String, dynamic>>(
      'https://open.er-api.com/v6/latest/EGP',
    );
    final rates = response.data?['rates'];
    final rate = rates is Map ? rates[currencyCode] : null;
    if (rate is num && rate > 0) return rate.toDouble();
    throw StateError('Exchange rate for  is unavailable.');
  }
}
