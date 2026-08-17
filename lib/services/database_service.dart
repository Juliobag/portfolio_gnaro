import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cycle.dart';
import '../models/piece_theatre.dart';
import '../models/award.dart';
import '../models/experience.dart';
import '../models/formation.dart';

class DatabaseService {
  FirebaseFirestore? _db;

  DatabaseService() {
    try {
      _db = FirebaseFirestore.instance;
    } catch (e) {
      print("Firestore not initialized: $e");
    }
  }

  // --- Portfolio Content ---
  
  // Get main content (Bio, Vision, etc.)
  Stream<DocumentSnapshot> getGlobalContent() {
    return _db?.collection('settings').doc('portfolio').snapshots() ?? const Stream.empty();
  }

  Future<void> updateGlobalContent(Map<String, dynamic> data) async {
    await _db?.collection('settings').doc('portfolio').set(data, SetOptions(merge: true));
  }

  // --- Cycles & Pieces ---

  Stream<List<Cycle>> getCycles() {
    return _db?.collection('cycles').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Cycle.fromMap({...doc.data(), 'id': doc.id})).toList()) ?? const Stream.empty();
  }

  Future<void> updatePiece(String cycleId, PieceTheatre piece) async {
    if (_db == null) return;
    DocumentReference cycleRef = _db!.collection('cycles').doc(cycleId);
    DocumentSnapshot doc = await cycleRef.get();
    if (doc.exists) {
      List<dynamic> pieces = doc.get('pieces');
      int index = pieces.indexWhere((p) => p['id'] == piece.id);
      if (index != -1) {
        pieces[index] = piece.toMap();
        await cycleRef.update({'pieces': pieces});
      }
    }
  }

  // --- Awards, Experiences, Formations ---
  
  Stream<List<Award>> getAwards() {
    return _db?.collection('awards').orderBy('year', descending: true).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Award.fromMap({...doc.data(), 'id': doc.id})).toList()) ?? const Stream.empty();
  }

  Stream<List<Experience>> getExperiences() {
    return _db?.collection('experiences').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Experience.fromMap({...doc.data(), 'id': doc.id})).toList()) ?? const Stream.empty();
  }

  Stream<List<Formation>> getFormations() {
    return _db?.collection('formations').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Formation.fromMap({...doc.data(), 'id': doc.id})).toList()) ?? const Stream.empty();
  }
}
