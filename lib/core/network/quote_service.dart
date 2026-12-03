import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../errors/app_failure.dart';

class QuoteSnapshot {
  final String pair;
  final double bid;
  final DateTime fetchedAt;

  const QuoteSnapshot({
    required this.pair,
    required this.bid,
    required this.fetchedAt,
  });
}

class QuoteService {
  final http.Client _client;
  final Duration timeoutDuration;

  QuoteService({
    http.Client? client,
    this.timeoutDuration = const Duration(seconds: 6),
  }) : _client = client ?? http.Client();

  Future<QuoteSnapshot> fetchUsdBrl() async {
    final uri = Uri.parse(
      'https://economia.awesomeapi.com.br/json/last/USD-BRL',
    );

    try {
      final response = await _client.get(uri).timeout(timeoutDuration);

      if (response.statusCode != 200) {
        throw const AppFailure(
          kind: FailureKind.server,
          userMessage: 'Cotação indisponível no momento.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> ||
          decoded['USDBRL'] is! Map<String, dynamic>) {
        throw const AppFailure(
          kind: FailureKind.server,
          userMessage: 'Resposta de cotação em formato inválido.',
        );
      }

      final usdBrl = decoded['USDBRL'] as Map<String, dynamic>;
      final bidValue = double.tryParse(usdBrl['bid']?.toString() ?? '');
      if (bidValue == null) {
        throw const AppFailure(
          kind: FailureKind.server,
          userMessage: 'Valor de cotação inválido.',
        );
      }

      return QuoteSnapshot(
        pair: 'USD-BRL',
        bid: bidValue,
        fetchedAt: DateTime.now(),
      );
    } on TimeoutException {
      throw const AppFailure(
        kind: FailureKind.timeout,
        userMessage: 'Tempo esgotado ao consultar cotação.',
      );
    } on AppFailure {
      rethrow;
    } catch (_) {
      throw const AppFailure(
        kind: FailureKind.network,
        userMessage: 'Sem conexão para atualizar cotação.',
      );
    }
  }
}
