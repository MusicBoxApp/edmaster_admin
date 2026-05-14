import 'package:cloud_firestore/cloud_firestore.dart';

class Teacher {
  final String id;
  final String schoolId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone; // 260971... format
  final List<String> subjectIds;
  final List<String> subjectNames; // denormalized
  final List<String> classIds;
  final List<String> classNames; // denormalized
  final String? qualification; // e.g. "B.Ed Mathematics"
  final DateTime? joinedAt;
  final bool isActive;

  const Teacher({
    required this.id,
    required this.schoolId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    this.subjectIds = const [],
    this.subjectNames = const [],
    this.classIds = const [],
    this.classNames = const [],
    this.qualification,
    this.joinedAt,
    this.isActive = true,
  });

  String get fullName => '$firstName $lastName';

  String get initials {
    final f = firstName.isNotEmpty ? firstName[0] : '';
    final l = lastName.isNotEmpty ? lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  String get subjectSummary => subjectNames.isEmpty
      ? 'No subjects assigned'
      : subjectNames.join(', ');

  String get classSummary => classNames.isEmpty
      ? 'No classes assigned'
      : classNames.join(', ');

  factory Teacher.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Teacher(
      id: doc.id,
      schoolId: d['schoolId'] ?? '',
      firstName: d['firstName'] ?? '',
      lastName: d['lastName'] ?? '',
      email: d['email'] ?? '',
      phone: d['phone'] ?? '',
      subjectIds: List<String>.from(d['subjectIds'] ?? []),
      subjectNames: List<String>.from(d['subjectNames'] ?? []),
      classIds: List<String>.from(d['classIds'] ?? []),
      classNames: List<String>.from(d['classNames'] ?? []),
      qualification: d['qualification'],
      joinedAt: d['joinedAt'] != null
          ? (d['joinedAt'] as Timestamp).toDate()
          : null,
      isActive: d['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'schoolId': schoolId,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
        'subjectIds': subjectIds,
        'subjectNames': subjectNames,
        'classIds': classIds,
        'classNames': classNames,
        'qualification': qualification,
        'joinedAt': joinedAt != null ? Timestamp.fromDate(joinedAt!) : null,
        'isActive': isActive,
      };

  Teacher copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    List<String>? subjectIds,
    List<String>? subjectNames,
    List<String>? classIds,
    List<String>? classNames,
    String? qualification,
    DateTime? joinedAt,
    bool? isActive,
  }) =>
      Teacher(
        id: id,
        schoolId: schoolId,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        subjectIds: subjectIds ?? this.subjectIds,
        subjectNames: subjectNames ?? this.subjectNames,
        classIds: classIds ?? this.classIds,
        classNames: classNames ?? this.classNames,
        qualification: qualification ?? this.qualification,
        joinedAt: joinedAt ?? this.joinedAt,
        isActive: isActive ?? this.isActive,
      );
}
