import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:wallet_unsaac/core/config/api_config.dart';
import 'package:wallet_unsaac/features/exchange/data/exchange_rate_mapper.dart';
import 'package:wallet_unsaac/features/exchange/domain/entities/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange/domain/failures/exchange_rate_failure.dart';
import 'package:wallet_unsaac/features/exchange/domain/repositories/exchange_rate_repository.dart';

/// Cliente REST para ExchangeRate-API Open Access (`open.er-api.com`).
///
/// Fuente pública sin clave obligatoria; admite inyección de token Bearer por
/// `--dart-define=EXCHANGE_RATE_API_KEY=...` para endpoints autenticados.
class OpenErExchangeRateRepository implements ExchangeRateRepository {
  OpenErExchangeRateRepository({
    http.Client? client,
    Uri? endpoint,
    String? apiKey,
    this.timeout = const Duration(seconds: 8),
    this.maxRetries = 1,
    this.retryDelay = const Duration(milliseconds: 400),
  }) : _client = client ?? http.Client(),
       _endpoint = endpoint ?? _defaultEndpoint(),
       _apiKey = apiKey ?? ApiConfig.exchangeRateApiKey;

  final http.Client _client;
  final Uri _endpoint;
  final String _apiKey;
  final Duration timeout;
  final int maxRetries;
  final Duration retryDelay;

  static Uri _defaultEndpoint() {
    final base = Uri.parse(ApiConfig.exchangeRateBaseUrl);
    return base.replace(path: '${base.path}/v6/latest/USD');
  }

  @override
  Future<ExchangeRate> fetchLatestRate() async {
    Object? lastError;
    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        return await _fetchOnce();
      } on ExchangeRateException catch (error) {
        lastError = error;
        final retriable =
            error.reason == ExchangeRateFailureReason.network ||
            error.reason == ExchangeRateFailureReason.timeout ||
            error.reason == ExchangeRateFailureReason.server;
        if (!retriable || attempt == maxRetries) rethrow;
        if (retryDelay > Duration.zero) await Future<void>.delayed(retryDelay);
      }
    }
    throw lastError!;
  }

  Future<ExchangeRate> _fetchOnce() async {
    try {
      final response = await _client
          .get(
            _endpoint,
            headers: {
              'Accept': 'application/json',
              if (_apiKey.isNotEmpty) 'Authorization': 'Bearer $_apiKey',
            },
          )
          .timeout(timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _statusError(response.statusCode);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ExchangeRateException(
          ExchangeRateFailureReason.invalidResponse,
          ExchangeRateMessages.invalidResponse,
        );
      }
      return ExchangeRateMapper.fromJson(decoded);
    } on ExchangeRateException {
      rethrow;
    } on TimeoutException {
      throw const ExchangeRateException(
        ExchangeRateFailureReason.timeout,
        ExchangeRateMessages.timeout,
      );
    } on SocketException {
      throw const ExchangeRateException(
        ExchangeRateFailureReason.network,
        ExchangeRateMessages.network,
      );
    } on http.ClientException {
      throw const ExchangeRateException(
        ExchangeRateFailureReason.network,
        ExchangeRateMessages.network,
      );
    } on FormatException {
      throw const ExchangeRateException(
        ExchangeRateFailureReason.invalidResponse,
        ExchangeRateMessages.invalidResponse,
      );
    }
  }

  ExchangeRateException _statusError(int status) {
    if (status == 401 || status == 403) {
      return const ExchangeRateException(
        ExchangeRateFailureReason.unauthorized,
        ExchangeRateMessages.unauthorized,
      );
    }
    if (status == 404) {
      return const ExchangeRateException(
        ExchangeRateFailureReason.notFound,
        ExchangeRateMessages.notFound,
      );
    }
    if (status >= 500) {
      return const ExchangeRateException(
        ExchangeRateFailureReason.server,
        ExchangeRateMessages.server,
      );
    }
    return ExchangeRateException(
      ExchangeRateFailureReason.unknown,
      '${ExchangeRateMessages.unknown} (HTTP $status)',
    );
  }
}
