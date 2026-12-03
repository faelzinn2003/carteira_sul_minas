import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/asset_position.dart';

class PortfolioRemoteDataSource {
  final FirebaseFirestore? _firestore;

  PortfolioRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  Future<List<AssetPosition>> fetchPositionsForUser(String uid) async {
    final snapshot = await _db
        .collection('positions')
        .where('ownerId', isEqualTo: uid)
        .get();
    return snapshot.docs
        .map((doc) => AssetPosition.fromFirestoreMap(doc.id, doc.data()))
        .toList();
  }

  Future<String> createPosition(AssetPosition position) async {
    final docRef = await _db
        .collection('positions')
        .add(position.toFirestoreMap());
    return docRef.id;
  }

  Future<void> updatePosition(AssetPosition position) async {
    await _db
        .collection('positions')
        .doc(position.id)
        .update(position.toFirestoreMap());
  }

  Future<void> deletePosition(String id) async {
    await _db.collection('positions').doc(id).delete();
  }
}
