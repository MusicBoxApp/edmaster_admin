import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/teacher.dart';

class TeacherService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String schoolId) =>
      _db.collection('schools').doc(schoolId).collection('teachers');

  Stream<List<Teacher>> watchTeachers(String schoolId) =>
      _col(schoolId)
          .where('isActive', isEqualTo: true)
          .orderBy('lastName')
          .snapshots()
          .map((s) => s.docs.map(Teacher.fromFirestore).toList());

  Future<Teacher?> getTeacher(String schoolId, String teacherId) async {
    final doc = await _col(schoolId).doc(teacherId).get();
    if (!doc.exists) return null;
    return Teacher.fromFirestore(doc);
  }

  Future<String> addTeacher(Teacher teacher) async {
    final ref = _col(teacher.schoolId).doc();
    await ref.set(teacher.toMap());
    return ref.id;
  }

  Future<void> updateTeacher(Teacher teacher) async {
    await _col(teacher.schoolId).doc(teacher.id).update(teacher.toMap());
  }

  Future<void> deleteTeacher(String schoolId, String teacherId) async {
    await _col(schoolId).doc(teacherId).update({
      'isActive': false,
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }
}
