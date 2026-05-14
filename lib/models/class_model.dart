import 'package:cloud_firestore/cloud_firestore.dart';

class ClassModel {
  final String id;
  final String schoolId;
  final String name;         // e.g. "Grade 8A"
  final String grade;        // e.g. "Grade 8"
  final String stream;       // e.g. "A"
  final String? classTeacherId;
  final String? classTeacherName; // denormalized
  final int capacity;
  final int studentCount;    // denormalized — updated on student add/remove
  final bool isActive;
  final DateTime createdAt;

  const ClassModel({
    required this.id,
    required this.schoolId,
    required this.name,
    required this.grade,
    required this.stream,
    this.classTeacherId,
    this.classTeacherName,
    this.capacity = 40,
    this.studentCount = 0,
    this.isActive = true,
    required this.createdAt,
  });

  double get occupancyPercent =>
      capacity > 0 ? (studentCount / capacity).clamp(0.0, 1.0) : 0;

  bool get isFull => studentCount >= capacity;

  factory ClassModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ClassModel(
      id: doc.id,
      schoolId: d['schoolId'] ?? '',
      name: d['name'] ?? '',
      grade: d['grade'] ?? '',
      stream: d['stream'] ?? '',
      classTeacherId: d['classTeacherId'],
      classTeacherName: d['classTeacherName'],
      capacity: d['capacity'] ?? 40,
      studentCount: d['studentCount'] ?? 0,
      isActive: d['isActive'] ?? true,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'schoolId': schoolId,
        'name': name,
        'grade': grade,
        'stream': stream,
        'classTeacherId': classTeacherId,
        'classTeacherName': classTeacherName,
        'capacity': capacity,
        'studentCount': studentCount,
        'isActive': isActive,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  ClassModel copyWith({
    String? name,
    String? grade,
    String? stream,
    String? classTeacherId,
    String? classTeacherName,
    int? capacity,
    int? studentCount,
    bool? isActive,
  }) =>
      ClassModel(
        id: id,
        schoolId: schoolId,
        name: name ?? this.name,
        grade: grade ?? this.grade,
        stream: stream ?? this.stream,
        classTeacherId: classTeacherId ?? this.classTeacherId,
        classTeacherName: classTeacherName ?? this.classTeacherName,
        capacity: capacity ?? this.capacity,
        studentCount: studentCount ?? this.studentCount,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
      );
}
