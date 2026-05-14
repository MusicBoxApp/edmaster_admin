import 'package:cloud_firestore/cloud_firestore.dart';

class Subject {
  final String id;
  final String schoolId;
  final String name;         // e.g. "Mathematics"
  final String code;         // e.g. "MATH"
  final String? description;
  final List<String> gradeIds; // which grades this subject applies to
  final bool isActive;
  final DateTime createdAt;

  const Subject({
    required this.id,
    required this.schoolId,
    required this.name,
    required this.code,
    this.description,
    this.gradeIds = const [],
    this.isActive = true,
    required this.createdAt,
  });

  factory Subject.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Subject(
      id: doc.id,
      schoolId: d['schoolId'] ?? '',
      name: d['name'] ?? '',
      code: (d['code'] ?? '').toUpperCase(),
      description: d['description'],
      gradeIds: List<String>.from(d['gradeIds'] ?? []),
      isActive: d['isActive'] ?? true,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'schoolId': schoolId,
        'name': name,
        'code': code.toUpperCase(),
        'description': description,
        'gradeIds': gradeIds,
        'isActive': isActive,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  Subject copyWith({
    String? name,
    String? code,
    String? description,
    List<String>? gradeIds,
    bool? isActive,
  }) =>
      Subject(
        id: id,
        schoolId: schoolId,
        name: name ?? this.name,
        code: code ?? this.code,
        description: description ?? this.description,
        gradeIds: gradeIds ?? this.gradeIds,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
      );
}
