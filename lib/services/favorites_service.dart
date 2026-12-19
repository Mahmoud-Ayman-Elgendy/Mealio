import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/meal.dart';

/// Favorites list + whether some local changes are still waiting for the server.
class FavoritesData {
  final List<Meal> meals;
  final bool pending;
  const FavoritesData(this.meals, this.pending);
}

/// Stores favorites at users/{uid}/favorites/{mealId}
/// Same account on any device => same uid => same favorites (real-time sync).
class FavoritesService {
  CollectionReference<Map<String, dynamic>> get _col => FirebaseFirestore
      .instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection('favorites');

  Stream<FavoritesData> favorites() => _col
      .orderBy('savedAt', descending: true)
      .snapshots(includeMetadataChanges: true)
      .map((s) => FavoritesData(
            s.docs.map((d) => Meal.fromMap(d.data())).toList(),
            s.metadata.hasPendingWrites,
          ));

  Stream<bool> isFavorite(String id) =>
      _col.doc(id).snapshots().map((d) => d.exists);

  // Not awaited in the UI: with offline persistence the write is queued.
  // If the SERVER rejects it (e.g. security rules), onError is called so the
  // user is told instead of the heart silently never syncing.
  void add(Meal m, {void Function(Object e)? onError}) => _col
      .doc(m.id)
      .set({...m.toMap(), 'savedAt': FieldValue.serverTimestamp()})
      .catchError((Object e) => onError?.call(e));

  void remove(String id, {void Function(Object e)? onError}) =>
      _col.doc(id).delete().catchError((Object e) => onError?.call(e));
}