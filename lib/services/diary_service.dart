import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dear_me/models/diary_model.dart';

class DiaryService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // Get the current user's ID
  String get _uid => _auth.currentUser!.uid;

  // Reference to this user's diary entries in Firestore
  CollectionReference get _entriesRef =>
      _firestore.collection('users').doc(_uid).collection('entries');

  // Add a new diary entry
  Future<void> addEntry(DiaryEntry entry) async {
    await _entriesRef.add(entry.toMap());
  }

  // Get all entries (newest first)
  Stream<List<DiaryEntry>> getEntries() {
    return _entriesRef
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => DiaryEntry.fromMap(
                  doc.id,
                  doc.data() as Map<String, dynamic>,
                ),
              )
              .toList(),
        );
  }

  // Get only favourite entries
  Stream<List<DiaryEntry>> getFavourites() {
    return _entriesRef
        .where('isFavourite', isEqualTo: true)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => DiaryEntry.fromMap(
                  doc.id,
                  doc.data() as Map<String, dynamic>,
                ),
              )
              .toList(),
        );
  }

  // Update an existing entry
  Future<void> updateEntry(DiaryEntry entry) async {
    await _entriesRef.doc(entry.id).update(entry.toMap());
  }

  // Delete an entry
  Future<void> deleteEntry(String id) async {
    await _entriesRef.doc(id).delete();
  }

  // Toggle favourite on/off
  Future<void> toggleFavourite(String id, bool current) async {
    await _entriesRef.doc(id).update({'isFavourite': !current});
  }
}
