import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/network/quote_service.dart';
import '../model/asset_position.dart';
import 'portfolio_local_cache.dart';
import 'portfolio_remote_datasource.dart';

enum DataOrigin { remote, cache }

class PortfolioLoadResult {
  final List<AssetPosition> items;
  final DataOrigin origin;
  final DateTime? cachedAt;
  final String? warningMessage;

  const PortfolioLoadResult({
    required this.items,
    required this.origin,
    this.cachedAt,
    this.warningMessage,
  });
}

class PortfolioRepository {
  final PortfolioRemoteDataSource _remote;
  final PortfolioLocalCache _cache;
  final QuoteService _quoteService;

  PortfolioRepository({
    required PortfolioRemoteDataSource remote,
    required PortfolioLocalCache cache,
    required QuoteService quoteService,
  }) : _remote = remote,
       _cache = cache,
       _quoteService = quoteService;

  Future<PortfolioLoadResult> loadPositions(String uid) async {
    try {
      final items = await _remote.fetchPositionsForUser(uid);
      await _cache.saveForUser(uid, items);
      return PortfolioLoadResult(items: items, origin: DataOrigin.remote);
    } on FirebaseException catch (e) {
      final cached = await _cache.readForUser(uid);
      if (cached != null) {
        return PortfolioLoadResult(
          items: cached.items,
          origin: DataOrigin.cache,
          cachedAt: cached.savedAt,
          warningMessage: 'Exibindo cache local (${e.code}).',
        );
      }
      throw AppFailure(
        kind: e.code == 'permission-denied'
            ? FailureKind.permission
            : FailureKind.network,
        userMessage: 'Não foi possível carregar a carteira.',
      );
    } catch (_) {
      final cached = await _cache.readForUser(uid);
      if (cached != null) {
        return PortfolioLoadResult(
          items: cached.items,
          origin: DataOrigin.cache,
          cachedAt: cached.savedAt,
          warningMessage: 'Sem rede: exibindo dados salvos localmente.',
        );
      }
      throw const AppFailure(
        kind: FailureKind.network,
        userMessage: 'Sem conexão e sem dados salvos no dispositivo.',
      );
    }
  }

  Future<void> addPosition(String uid, AssetPosition position) async {
    try {
      final itemWithOwner = position.copyWith(ownerId: uid);
      final id = await _remote.createPosition(itemWithOwner);
      final current = await loadPositions(uid);
      final updated = [...current.items, itemWithOwner.copyWith(id: id)];
      await _cache.saveForUser(uid, updated);
    } on FirebaseException catch (e) {
      throw AppFailure(
        kind: e.code == 'permission-denied'
            ? FailureKind.permission
            : FailureKind.server,
        userMessage: 'Falha ao salvar ativo na carteira.',
      );
    }
  }

  Future<void> editPosition(String uid, AssetPosition position) async {
    try {
      await _remote.updatePosition(position.copyWith(ownerId: uid));
      final cached = await _cache.readForUser(uid);
      if (cached != null) {
        final next = cached.items
            .map(
              (e) => e.id == position.id ? position.copyWith(ownerId: uid) : e,
            )
            .toList();
        await _cache.saveForUser(uid, next);
      }
    } on FirebaseException {
      throw const AppFailure(
        kind: FailureKind.server,
        userMessage: 'Falha ao atualizar ativo.',
      );
    }
  }

  Future<void> removePosition(String uid, String id) async {
    try {
      await _remote.deletePosition(id);
      final cached = await _cache.readForUser(uid);
      if (cached != null) {
        final next = cached.items.where((e) => e.id != id).toList();
        await _cache.saveForUser(uid, next);
      }
    } on FirebaseException {
      throw const AppFailure(
        kind: FailureKind.server,
        userMessage: 'Falha ao remover ativo.',
      );
    }
  }

  Future<QuoteSnapshot> fetchUsdBrlQuote() => _quoteService.fetchUsdBrl();

  Future<void> clearUserCache(String uid) => _cache.clearForUser(uid);
}
