import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/timetable_slot.dart';

class TimetableService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String schoolId) =>
      _db.collection('schools').doc(schoolId).collection('timetable');

  /// Watch all slots for a specific class
  Stream<List<TimetableSlot>> watchSlots(
          String schoolId, String classId) =>
      _col(schoolId)
          .where('classId', isEqualTo: classId)
          .snapshots()
          .map((s) => s.docs.map(TimetableSlot.fromFirestore).toList());

  /// Check if a teacher already has a slot at this day + period
  Future<bool> isTeacherBusy({
    required String schoolId,
    required String teacherId,
    required int dayOfWeek,
    required String periodId,
    String? excludeSlotId, // when editing an existing slot
  }) async {
    final query = await _col(schoolId)
        .where('teacherId', isEqualTo: teacherId)
        .where('dayOfWeek', isEqualTo: dayOfWeek)
        .where('periodId', isEqualTo: periodId)
        .get();

    return query.docs.any((d) => d.id != excludeSlotId);
  }

  Future<String> addSlot(TimetableSlot slot) async {
    final ref = _col(slot.schoolId).doc();
    await ref.set(slot.toMap());
    return ref.id;
  }

  Future<void> updateSlot(TimetableSlot slot) async {
    await _col(slot.schoolId).doc(slot.id).update(slot.toMap());
  }

  Future<void> deleteSlot(String schoolId, String slotId) async {
    await _col(schoolId).doc(slotId).delete();
  }

  /// Delete all slots for a class (when clearing entire timetable)
  Future<void> clearClassTimetable(
      String schoolId, String classId) async {
    final batch = _db.batch();
    final docs = await _col(schoolId)
        .where('classId', isEqualTo: classId)
        .get();
    for (final doc in docs.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
