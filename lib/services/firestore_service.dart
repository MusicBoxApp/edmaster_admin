import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/class_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Users
  Future<User?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return User.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<User>> getAllUsers() {
    return _firestore.collection('users').snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => User.fromFirestore(doc))
          .toList(),
    );
  }

  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Classes
  Future<SchoolClass?> getClass(String classId) async {
    try {
      final doc = await _firestore.collection('classes').doc(classId).get();
      if (doc.exists) {
        return SchoolClass.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<SchoolClass>> getAllClasses() {
    return _firestore.collection('classes').snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => SchoolClass.fromFirestore(doc))
          .toList(),
    );
  }

  Future<void> createClass(SchoolClass schoolClass) async {
    try {
      await _firestore
          .collection('classes')
          .doc(schoolClass.id)
          .set(schoolClass.toFirestore());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateClass(String classId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('classes').doc(classId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteClass(String classId) async {
    try {
      await _firestore.collection('classes').doc(classId).delete();
    } catch (e) {
      rethrow;
    }
  }
}
