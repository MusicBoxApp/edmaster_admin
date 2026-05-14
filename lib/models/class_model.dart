import 'package:cloud_firestore/cloud_firestore.dart';

class SchoolClass {
  final String id;
  final String name;
  final String gradeLevel;
  final String section;
  final String classTeacherId;
  final List<String> studentIds;
  final int capacity;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  SchoolClass({
    required this.id,
    required this.name,
    required this.gradeLevel,
    required this.section,
    required this.classTeacherId,
    required this.studentIds,
    required this.capacity,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  int get enrolledStudents => studentIds.length;

  factory SchoolClass.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return SchoolClass(
      id: doc.id,
      name: data['name'] as String,
      gradeLevel: data['gradeLevel'] as String,
      section: data['section'] as String,
      classTeacherId: data['classTeacherId'] as String,
      studentIds: List<String>.from(data['studentIds'] as List? ?? []),
      capacity: data['capacity'] as int? ?? 50,
      isActive: data['isActive'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'gradeLevel': gradeLevel,
      'section': section,
      'classTeacherId': classTeacherId,
      'studentIds': studentIds,
      'capacity': capacity,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
