import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cycle.dart';
import '../models/piece_theatre.dart';
import '../models/award.dart';
import '../models/experience.dart';
import '../models/formation.dart';

class DatabaseService {
  late final FirebaseFirestore _db;

  DatabaseService() {
    _db = FirebaseFirestore.instance;
  }

  // --- Portfolio Content ---

  // Get main content (Bio, Vision, etc.)
  Stream<DocumentSnapshot> getGlobalContent() {
    return _db.collection('settings').doc('portfolio').snapshots();
  }

  Future<void> updateGlobalContent(Map<String, dynamic> data) async {
    await _db
        .collection('settings')
        .doc('portfolio')
        .set(data, SetOptions(merge: true));
  }

  // --- Cycles & Pieces ---

  Stream<List<Cycle>> getCycles() {
    return _db.collection('cycles').snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => Cycle.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      list.sort((a, b) => a.order.compareTo(b.order));
      return list;
    });
  }

  Future<void> addCycle(Cycle cycle) async {
    // Get current count for order
    await _db
        .collection('cycles')
        .add(
          cycle.copyWith(order: DateTime.now().microsecondsSinceEpoch).toMap(),
        );
  }

  Future<void> updateCycle(Cycle cycle) async {
    await _db
        .collection('cycles')
        .doc(cycle.id)
        .set(cycle.toMap(), SetOptions(merge: true));
  }

  Future<void> updateCyclesOrder(List<Cycle> cycles) async {
    final batch = _db.batch();
    for (int i = 0; i < cycles.length; i++) {
      batch.update(_db.collection('cycles').doc(cycles[i].id), {'order': i});
    }
    await batch.commit();
  }

  Future<void> deleteCycle(String cycleId) async {
    await _db.collection('cycles').doc(cycleId).delete();
  }

  Future<void> addPiece(String cycleId, PieceTheatre piece) async {
    DocumentReference cycleRef = _db.collection('cycles').doc(cycleId);
    await cycleRef.update({
      'pieces': FieldValue.arrayUnion([piece.toMap()]),
    });
  }

  Future<void> updatePiece(String cycleId, PieceTheatre piece) async {
    DocumentReference cycleRef = _db.collection('cycles').doc(cycleId);
    DocumentSnapshot doc = await cycleRef.get();
    if (doc.exists) {
      List<dynamic> pieces = List.from(doc.get('pieces'));
      int index = pieces.indexWhere((p) => p['id'] == piece.id);
      if (index != -1) {
        pieces[index] = piece.toMap();
        await cycleRef.update({'pieces': pieces});
      }
    }
  }

  Future<void> deletePiece(String cycleId, String pieceId) async {
    DocumentReference cycleRef = _db.collection('cycles').doc(cycleId);
    DocumentSnapshot doc = await cycleRef.get();
    if (doc.exists) {
      List<dynamic> pieces = List.from(doc.get('pieces'));
      pieces.removeWhere((p) => p['id'] == pieceId);
      await cycleRef.update({'pieces': pieces});
    }
  }

  Future<void> updatePiecesOrder(
    String cycleId,
    List<PieceTheatre> pieces,
  ) async {
    await _db.collection('cycles').doc(cycleId).update({
      'pieces': pieces.map((p) => p.toMap()).toList(),
    });
  }

  // --- Awards, Experiences, Formations ---

  Stream<List<Award>> getAwards() {
    return _db.collection('awards').snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => Award.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      list.sort((a, b) => a.order.compareTo(b.order));
      return list;
    });
  }

  Future<void> addAward(Award award) async {
    await _db
        .collection('awards')
        .add(
          award.copyWith(order: DateTime.now().microsecondsSinceEpoch).toMap(),
        );
  }

  Future<void> updateAward(Award award) async {
    await _db
        .collection('awards')
        .doc(award.id)
        .set(award.toMap(), SetOptions(merge: true));
  }

  Future<void> updateAwardsOrder(List<Award> awards) async {
    final batch = _db.batch();
    for (int i = 0; i < awards.length; i++) {
      batch.update(_db.collection('awards').doc(awards[i].id), {'order': i});
    }
    await batch.commit();
  }

  Future<void> deleteAward(String awardId) async {
    await _db.collection('awards').doc(awardId).delete();
  }

  Stream<List<Experience>> getExperiences() {
    return _db.collection('experiences').snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => Experience.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      list.sort((a, b) => a.order.compareTo(b.order));
      return list;
    });
  }

  Future<void> addExperience(Experience experience) async {
    await _db
        .collection('experiences')
        .add(
          experience
              .copyWith(order: DateTime.now().microsecondsSinceEpoch)
              .toMap(),
        );
  }

  Future<void> updateExperience(Experience experience) async {
    await _db
        .collection('experiences')
        .doc(experience.id)
        .set(experience.toMap(), SetOptions(merge: true));
  }

  Future<void> updateExperiencesOrder(List<Experience> experiences) async {
    final batch = _db.batch();
    for (int i = 0; i < experiences.length; i++) {
      batch.update(_db.collection('experiences').doc(experiences[i].id), {
        'order': i,
      });
    }
    await batch.commit();
  }

  Future<void> deleteExperience(String experienceId) async {
    await _db.collection('experiences').doc(experienceId).delete();
  }

  Stream<List<Formation>> getFormations() {
    return _db.collection('formations').snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => Formation.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      list.sort((a, b) => a.order.compareTo(b.order));
      return list;
    });
  }

  Future<void> addFormation(Formation formation) async {
    await _db
        .collection('formations')
        .add(
          formation
              .copyWith(order: DateTime.now().microsecondsSinceEpoch)
              .toMap(),
        );
  }

  Future<void> updateFormation(Formation formation) async {
    await _db
        .collection('formations')
        .doc(formation.id)
        .set(formation.toMap(), SetOptions(merge: true));
  }

  Future<void> updateFormationsOrder(List<Formation> formations) async {
    final batch = _db.batch();
    for (int i = 0; i < formations.length; i++) {
      batch.update(_db.collection('formations').doc(formations[i].id), {
        'order': i,
      });
    }
    await batch.commit();
  }

  Future<void> deleteFormation(String formationId) async {
    await _db.collection('formations').doc(formationId).delete();
  }
}
