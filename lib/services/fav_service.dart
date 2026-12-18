import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/meal.dart';

// Favorites live in: users/{uid}/favorites/{mealId}
class FavService {
  CollectionReference<Map<String, dynamic>> get _col => FirebaseFirestore
      .instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection('favorites');

  Stream<QuerySnapshot<Map<String, dynamic>>> all() => _col.snapshots();

  Stream<DocumentSnapshot<Map<String, dynamic>>> one(String id) =>
      _col.doc(id).snapshots();

  Future<void> add(Meal m) => _col.doc(m.id).set(m.toJson());

  Future<void> remove(String id) => _col.doc(id).delete();
}
