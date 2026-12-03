class AssetPosition {
  final String id;
  final String ownerId;
  final String ticker;
  final String assetType;
  final double quantity;
  final double averagePrice;
  final String? attachmentNote;

  const AssetPosition({
    required this.id,
    required this.ownerId,
    required this.ticker,
    required this.assetType,
    required this.quantity,
    required this.averagePrice,
    this.attachmentNote,
  });

  double get totalCost => quantity * averagePrice;

  AssetPosition copyWith({
    String? id,
    String? ownerId,
    String? ticker,
    String? assetType,
    double? quantity,
    double? averagePrice,
    String? attachmentNote,
  }) {
    return AssetPosition(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      ticker: ticker ?? this.ticker,
      assetType: assetType ?? this.assetType,
      quantity: quantity ?? this.quantity,
      averagePrice: averagePrice ?? this.averagePrice,
      attachmentNote: attachmentNote ?? this.attachmentNote,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'ownerId': ownerId,
      'ticker': ticker.toUpperCase().trim(),
      'assetType': assetType,
      'quantity': quantity,
      'averagePrice': averagePrice,
      'attachmentNote': attachmentNote,
    };
  }

  factory AssetPosition.fromFirestoreMap(String id, Map<String, dynamic> map) {
    return AssetPosition(
      id: id,
      ownerId: (map['ownerId'] ?? '') as String,
      ticker: (map['ticker'] ?? '') as String,
      assetType: (map['assetType'] ?? 'FII') as String,
      quantity: ((map['quantity'] ?? 0) as num).toDouble(),
      averagePrice: ((map['averagePrice'] ?? 0) as num).toDouble(),
      attachmentNote: map['attachmentNote'] as String?,
    );
  }

  Map<String, dynamic> toJsonMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'ticker': ticker,
      'assetType': assetType,
      'quantity': quantity,
      'averagePrice': averagePrice,
      'attachmentNote': attachmentNote,
    };
  }

  factory AssetPosition.fromJsonMap(Map<String, dynamic> map) {
    return AssetPosition(
      id: (map['id'] ?? '') as String,
      ownerId: (map['ownerId'] ?? '') as String,
      ticker: (map['ticker'] ?? '') as String,
      assetType: (map['assetType'] ?? 'FII') as String,
      quantity: ((map['quantity'] ?? 0) as num).toDouble(),
      averagePrice: ((map['averagePrice'] ?? 0) as num).toDouble(),
      attachmentNote: map['attachmentNote'] as String?,
    );
  }
}
