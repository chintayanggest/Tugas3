import 'package:cloud_firestore/cloud_firestore.dart';

// 1. MODEL CLASS
class Item {
  final String id;
  final String name;
  final int point;

  Item({
    required this.id,
    required this.name,
    required this.point
  });

  factory Item.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    if (data == null) {
      throw StateError('Data dokumen kosong!');
    }

    return Item(
        id: doc.id,
        name: data['name'] as String? ?? "No Name",
        point: (data['point'] as num?)?.toInt() ?? 0
    );
  }
}

// 2. SERVICE CLASS
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String collectionName = 'user_items'; // Make sure this matches your previous code

  // ---- CREATE ---- //
  Future<void> addItem(String name, int point) {
    return _db.collection(collectionName).add({
      'name': name,
      'point': point,
    });
  }

  // ---- READ ---- //
  Stream<List<Item>> getItems() {
    return _db.collection(collectionName)
        .snapshots()
        .map((snapshots) =>
        snapshots.docs.map((doc) => Item.fromFirestore(doc)).toList()
    );
  }

  // ---- UPDATE (NEW) ---- //
  Future<void> updateItem(String id, String name, int point) {
    return _db.collection(collectionName).doc(id).update({
      'name': name,
      'point': point
    });
  }

  // ---- DELETE (NEW) ---- //
  Future<void> deleteItem(String id) {
    return _db.collection(collectionName).doc(id).delete();
  }
}