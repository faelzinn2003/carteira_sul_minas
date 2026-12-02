import 'package:flutter/foundation.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/network/quote_service.dart';
import '../data/portfolio_repository.dart';
import '../model/asset_position.dart';

enum PortfolioViewState { loading, success, empty, error }

class PortfolioViewModel extends ChangeNotifier {
  final PortfolioRepository _repository;

  PortfolioViewModel({required PortfolioRepository repository})
      : _repository = repository;

  PortfolioViewState _state = PortfolioViewState.loading;
  List<AssetPosition> _items = const [];
  DataOrigin _origin = DataOrigin.remote;
  DateTime? _cachedAt;
  String? _bannerMessage;
  String? _errorMessage;
  QuoteSnapshot? _quote;
  String? _quoteError;
  bool _isLoadingQuote = false;
  int _requestCounter = 0;

  PortfolioViewState get state => _state;
  List<AssetPosition> get items => List.unmodifiable(_items);
  DataOrigin get origin => _origin;
  DateTime? get cachedAt => _cachedAt;
  String? get bannerMessage => _bannerMessage;
  String? get errorMessage => _errorMessage;
  QuoteSnapshot? get quote => _quote;
  String? get quoteError => _quoteError;
  bool get isLoadingQuote => _isLoadingQuote;

  double get totalInvested =>
      _items.fold(0, (sum, item) => sum + item.totalCost);

  Future<void> loadPortfolio(String uid) async {
    final currentRequest = ++_requestCounter;
    _state = PortfolioViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.loadPositions(uid);
      if (currentRequest != _requestCounter) return;

      _items = result.items;
      _origin = result.origin;
      _cachedAt = result.cachedAt;
      _bannerMessage = result.warningMessage;
      _errorMessage = null;
      _state = _items.isEmpty
          ? PortfolioViewState.empty
          : PortfolioViewState.success;
      notifyListeners();
    } on AppFailure catch (e) {
      if (currentRequest != _requestCounter) return;
      _errorMessage = e.userMessage;
      _state = PortfolioViewState.error;
      notifyListeners();
    } catch (_) {
      if (currentRequest != _requestCounter) return;
      _errorMessage = 'Erro inesperado ao carregar a carteira.';
      _state = PortfolioViewState.error;
      notifyListeners();
    }
  }

  Future<void> retry(String uid) => loadPortfolio(uid);

  Future<void> refreshQuote() async {
    _isLoadingQuote = true;
    _quoteError = null;
    notifyListeners();

    try {
      _quote = await _repository.fetchUsdBrlQuote();
    } on AppFailure catch (e) {
      _quoteError = e.userMessage;
    } catch (_) {
      _quoteError = 'Falha ao atualizar cotação.';
    } finally {
      _isLoadingQuote = false;
      notifyListeners();
    }
  }

  Future<bool> savePosition(String uid, AssetPosition position) async {
    try {
      if (position.id.isEmpty) {
        await _repository.addPosition(uid, position);
      } else {
        await _repository.editPosition(uid, position);
      }
      await loadPortfolio(uid);
      return true;
    } on AppFailure catch (e) {
      _errorMessage = e.userMessage;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePosition(String uid, String id) async {
    try {
      await _repository.removePosition(uid, id);
      await loadPortfolio(uid);
      return true;
    } on AppFailure catch (e) {
      _errorMessage = e.userMessage;
      notifyListeners();
      return false;
    }
  }

  Future<void> clearCacheOnLogout(String uid) async {
    await _repository.clearUserCache(uid);
    _items = const [];
    _bannerMessage = null;
    _cachedAt = null;
    notifyListeners();
  }
}