import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/asset_position.dart';

class PortfolioRemoteDataSource {
  final FirebaseFirestore _firestore;

  PortfolioRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference> get _collection =>
      _firestore.collection('positions');

  Future<List<AssetPosition>> fetchPositionsForUser(String uid) async {
    final snapshot = await _collection.where('ownerId', isEqualTo: uid).get();
    return snapshot.docs
        .map((doc) => AssetPosition.fromFirestoreMap(doc.id, doc.data()))
        .toList();
  }

  Future<String> createPosition(AssetPosition position) async {
    final docRef = await _collection.add(position.toFirestoreMap());
    return docRef.id;
  }

  Future<void> updatePosition(AssetPosition position) async {
    await _collection.doc(position.id).update(position.toFirestoreMap());
  }

  Future<void> deletePosition(String id) async {
    await _collection.doc(id).delete();
  }
}