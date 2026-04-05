import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/person_model.dart';
import '../models/dena_paona_model.dart';
import 'hive_service.dart';

class DenaPaonaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  // ========== Person Management ==========

  Future<void> addPerson(PersonModel person) async {
    if (_userId == null) throw Exception('User not logged in');

    final box = HiveService.getPersonBox();
    await box.put(person.id, person);

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('persons')
          .doc(person.id)
          .set(person.toJson());
      print('✅ Person saved to Firestore');
    } catch (e) {
      print('❌ Error saving person to Firestore: $e');
    }
  }

  Future<void> updatePerson(PersonModel person) async {
    if (_userId == null) throw Exception('User not logged in');

    final box = HiveService.getPersonBox();
    await box.put(person.id, person);

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('persons')
          .doc(person.id)
          .update(person.toJson());
      print('✅ Person updated in Firestore');
    } catch (e) {
      print('❌ Error updating person in Firestore: $e');
    }
  }

  Future<void> deletePerson(String personId) async {
    if (_userId == null) throw Exception('User not logged in');

    final box = HiveService.getPersonBox();
    await box.delete(personId);

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('persons')
          .doc(personId)
          .delete();
      print('✅ Person deleted from Firestore');
    } catch (e) {
      print('❌ Error deleting person from Firestore: $e');
    }
  }

  List<PersonModel> getAllPersons() {
    final box = HiveService.getPersonBox();
    return box.values.where((p) => p.userId == _userId).toList();
  }

  PersonModel? getPersonById(String personId) {
    final box = HiveService.getPersonBox();
    return box.get(personId);
  }

  // ========== Dena-Paona Management ==========

  Future<void> addDenaPaona(DenaPaonaModel denaPaona) async {
    if (_userId == null) throw Exception('User not logged in');

    final box = HiveService.getDenaPaonaBox();
    await box.put(denaPaona.id, denaPaona);

    // Update person's total
    final person = getPersonById(denaPaona.personId);
    if (person != null) {
      if (denaPaona.type == 'receivable') {
        person.totalReceivable += denaPaona.amount;
      } else {
        person.totalPayable += denaPaona.amount;
      }
      await updatePerson(person);
    }

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('dena_paona')
          .doc(denaPaona.id)
          .set(denaPaona.toJson());
      print('✅ Dena-Paona saved to Firestore');
    } catch (e) {
      print('❌ Error saving dena-paona to Firestore: $e');
    }
  }

  Future<void> updateDenaPaona(DenaPaonaModel denaPaona) async {
    if (_userId == null) throw Exception('User not logged in');

    final box = HiveService.getDenaPaonaBox();
    final old = box.get(denaPaona.id);
    await box.put(denaPaona.id, denaPaona);

    // Update person's total if status changed
    if (old != null &&
        old.status != denaPaona.status &&
        denaPaona.status == 'paid') {
      final person = getPersonById(denaPaona.personId);
      if (person != null) {
        if (denaPaona.type == 'receivable') {
          person.totalReceivable -= denaPaona.amount;
        } else {
          person.totalPayable -= denaPaona.amount;
        }
        await updatePerson(person);
      }
    }

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('dena_paona')
          .doc(denaPaona.id)
          .update(denaPaona.toJson());
      print('✅ Dena-Paona updated in Firestore');
    } catch (e) {
      print('❌ Error updating dena-paona in Firestore: $e');
    }
  }

  Future<void> deleteDenaPaona(String denaPaonaId) async {
    if (_userId == null) throw Exception('User not logged in');

    final box = HiveService.getDenaPaonaBox();
    final denaPaona = box.get(denaPaonaId);

    if (denaPaona != null && denaPaona.status == 'pending') {
      // Update person's total
      final person = getPersonById(denaPaona.personId);
      if (person != null) {
        if (denaPaona.type == 'receivable') {
          person.totalReceivable -= denaPaona.amount;
        } else {
          person.totalPayable -= denaPaona.amount;
        }
        await updatePerson(person);
      }
    }

    await box.delete(denaPaonaId);

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('dena_paona')
          .doc(denaPaonaId)
          .delete();
      print('✅ Dena-Paona deleted from Firestore');
    } catch (e) {
      print('❌ Error deleting dena-paona from Firestore: $e');
    }
  }

  List<DenaPaonaModel> getAllDenaPaona() {
    final box = HiveService.getDenaPaonaBox();
    return box.values.where((d) => d.userId == _userId).toList();
  }

  List<DenaPaonaModel> getDenaPaonaByPerson(String personId) {
    final all = getAllDenaPaona();
    return all.where((d) => d.personId == personId).toList();
  }

  List<DenaPaonaModel> getPendingDenaPaona() {
    final all = getAllDenaPaona();
    return all.where((d) => d.status == 'pending').toList();
  }

  // Mark as paid
  Future<void> markAsPaid(String denaPaonaId) async {
    final box = HiveService.getDenaPaonaBox();
    final denaPaona = box.get(denaPaonaId);
    if (denaPaona == null) return;

    denaPaona.status = 'paid';
    await updateDenaPaona(denaPaona);
  }

  // Sync from Firestore
  Future<void> syncFromFirestore() async {
    if (_userId == null) return;

    try {
      // Sync persons
      final personsSnapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('persons')
          .get();

      final personBox = HiveService.getPersonBox();
      for (var doc in personsSnapshot.docs) {
        final person = PersonModel.fromJson(doc.data());
        await personBox.put(person.id, person);
      }

      // Sync dena-paona
      final denaPaonaSnapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('dena_paona')
          .get();

      final denaPaonaBox = HiveService.getDenaPaonaBox();
      for (var doc in denaPaonaSnapshot.docs) {
        final denaPaona = DenaPaonaModel.fromJson(doc.data());
        await denaPaonaBox.put(denaPaona.id, denaPaona);
      }

      print('✅ Dena-Paona synced from Firestore');
    } catch (e) {
      print('❌ Error syncing dena-paona from Firestore: $e');
    }
  }
}
