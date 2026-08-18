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

  Future<void> addCycle(Cycle cycle) async {
    await _db?.collection('cycles').add(cycle.toMap());
  }

  Future<void> updateCycle(Cycle cycle) async {
    await _db?.collection('cycles').doc(cycle.id).update(cycle.toMap());
  }

  Future<void> deleteCycle(String cycleId) async {
    await _db?.collection('cycles').doc(cycleId).delete();
  }

  Future<void> addPiece(String cycleId, PieceTheatre piece) async {
    if (_db == null) return;
    DocumentReference cycleRef = _db!.collection('cycles').doc(cycleId);
    await cycleRef.update({
      'pieces': FieldValue.arrayUnion([piece.toMap()])
    });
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

  Future<void> deletePiece(String cycleId, String pieceId) async {
    if (_db == null) return;
    DocumentReference cycleRef = _db!.collection('cycles').doc(cycleId);
    DocumentSnapshot doc = await cycleRef.get();
    if (doc.exists) {
      List<dynamic> pieces = doc.get('pieces');
      pieces.removeWhere((p) => p['id'] == pieceId);
      await cycleRef.update({'pieces': pieces});
    }
  }

  // --- Awards, Experiences, Formations ---
  
  Stream<List<Award>> getAwards() {
    return _db?.collection('awards').orderBy('year', descending: true).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Award.fromMap({...doc.data(), 'id': doc.id})).toList()) ?? const Stream.empty();
  }

  Future<void> addAward(Award award) async {
    await _db?.collection('awards').add(award.toMap());
  }

  Future<void> updateAward(Award award) async {
    await _db?.collection('awards').doc(award.id).update(award.toMap());
  }

  Future<void> deleteAward(String awardId) async {
    await _db?.collection('awards').doc(awardId).delete();
  }

  Stream<List<Experience>> getExperiences() {
    return _db?.collection('experiences').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Experience.fromMap({...doc.data(), 'id': doc.id})).toList()) ?? const Stream.empty();
  }

  Future<void> addExperience(Experience experience) async {
    await _db?.collection('experiences').add(experience.toMap());
  }

  Future<void> updateExperience(Experience experience) async {
    await _db?.collection('experiences').doc(experience.id).update(experience.toMap());
  }

  Future<void> deleteExperience(String experienceId) async {
    await _db?.collection('experiences').doc(experienceId).delete();
  }

  Stream<List<Formation>> getFormations() {
    return _db?.collection('formations').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Formation.fromMap({...doc.data(), 'id': doc.id})).toList()) ?? const Stream.empty();
  }

  Future<void> addFormation(Formation formation) async {
    await _db?.collection('formations').add(formation.toMap());
  }

  Future<void> updateFormation(Formation formation) async {
    await _db?.collection('formations').doc(formation.id).update(formation.toMap());
  }

  Future<void> deleteFormation(String formationId) async {
    await _db?.collection('formations').doc(formationId).delete();
  }
}
