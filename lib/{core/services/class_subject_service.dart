import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/class_model.dart';
import '../models/subject.dart';

// ─── Class Service ────────────────────────────────────────────────────────────

class ClassService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String schoolId) =>
      _db.collection('schools').doc(schoolId).collection('classes');

  Stream<List<ClassModel>> watchClasses(String schoolId) =>
      _col(schoolId)
          .where('isActive', isEqualTo: true)
          .orderBy('name')
          .snapshots()
          .map((s) => s.docs.map(ClassModel.fromFirestore).toList());

  Future<String> addClass(ClassModel cls) async {
    final ref = _col(cls.schoolId).doc();
    await ref.set(cls.toMap());
    return ref.id;
  }

  Future<void> updateClass(ClassModel cls) async {
    await _col(cls.schoolId).doc(cls.id).update(cls.toMap());
  }

  Future<void> deleteClass(String schoolId, String classId) async {
    await _col(schoolId).doc(classId).update({
      'isActive': false,
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }
}

// ─── Subject Service ──────────────────────────────────────────────────────────

class SubjectService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String schoolId) =>
      _db.collection('schools').doc(schoolId).collection('subjects');

  Stream<List<Subject>> watchSubjects(String schoolId) =>
      _col(schoolId)
          .where('isActive', isEqualTo: true)
          .orderBy('name')
          .snapshots()
          .map((s) => s.docs.map(Subject.fromFirestore).toList());

  Future<String> addSubject(Subject subject) async {
    final ref = _col(subject.schoolId).doc();
    await ref.set(subject.toMap());
    return ref.id;
  }

  Future<void> updateSubject(Subject subject) async {
    await _col(subject.schoolId).doc(subject.id).update(subject.toMap());
  }

  Future<void> deleteSubject(String schoolId, String subjectId) async {
    await _col(schoolId).doc(subjectId).update({
      'isActive': false,
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }
}
