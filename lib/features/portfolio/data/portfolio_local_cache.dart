import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/asset_position.dart';

class CachedPortfolio {
  final List<AssetPosition> items;
  final DateTime savedAt;

  const CachedPortfolio({
    required this.items,
    required this.savedAt,
  });
}

class PortfolioLocalCache {
  static String _itemsKey(String uid) => 'portfolio_items_$uid';
  static String _timeKey(String uid) => 'portfolio_time_$uid';

  Future<void> saveForUser(String uid, List<AssetPosition> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJsonMap()).toList());
    await prefs.setString(_itemsKey(uid), encoded);
    await prefs.setString(_timeKey(uid), DateTime.now().toIso8601String());
  }

  Future<CachedPortfolio?> readForUser(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_itemsKey(uid));
    final timeRaw = prefs.getString(_timeKey(uid));
    if (raw == null || timeRaw == null) return null;

    final decoded = jsonDecode(raw);
    if (decoded is! List) return null;

    final savedAt = DateTime.tryParse(timeRaw);
    if (savedAt == null) return null;

    final items = decoded
        .where((e) => e is Map)
        .map((e) => AssetPosition.fromJsonMap(Map<String, dynamic>.from(e)))
        .toList();

    return CachedPortfolio(items: items, savedAt: savedAt);
  }

  Future<void> clearForUser(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_itemsKey(uid));
    await prefs.remove(_timeKey(uid));
  }
}
