import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student.dart';

class StudentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String schoolId) =>
      _db.collection('schools').doc(schoolId).collection('students');

  // ─── Read ────────────────────────────────────────────────────────────────

  Stream<List<Student>> watchStudents(String schoolId) =>
      _col(schoolId)
          .where('isActive', isEqualTo: true)
          .orderBy('lastName')
          .snapshots()
          .map((s) => s.docs.map(Student.fromFirestore).toList());

  Future<Student?> getStudent(String schoolId, String studentId) async {
    final doc = await _col(schoolId).doc(studentId).get();
    if (!doc.exists) return null;
    return Student.fromFirestore(doc);
  }

  // ─── Write ───────────────────────────────────────────────────────────────

  Future<String> addStudent(Student student) async {
    final ref = _col(student.schoolId).doc();
    await ref.set(student.toMap());
    return ref.id;
  }

  Future<void> updateStudent(Student student) async {
    await _col(student.schoolId).doc(student.id).update(student.toMap());
  }

  /// Soft delete — sets isActive = false, preserves attendance history
  Future<void> deleteStudent(String schoolId, String studentId) async {
    await _col(schoolId).doc(studentId).update({
      'isActive': false,
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }
}
