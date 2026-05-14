import 'package:cloud_firestore/cloud_firestore.dart';

enum Gender { male, female, other }

class Student {
  final String id;
  final String schoolId;
  final String firstName;
  final String lastName;
  final String classId;
  final String className; // denormalized for display
  final Gender gender;
  final DateTime dateOfBirth;
  final String? parentPhone; // 260971... format
  final String? parentName;
  final String? address;
  final DateTime enrolledAt;
  final bool isActive;

  const Student({
    required this.id,
    required this.schoolId,
    required this.firstName,
    required this.lastName,
    required this.classId,
    required this.className,
    required this.gender,
    required this.dateOfBirth,
    this.parentPhone,
    this.parentName,
    this.address,
    required this.enrolledAt,
    this.isActive = true,
  });

  String get fullName => '$firstName $lastName';

  String get initials {
    final f = firstName.isNotEmpty ? firstName[0] : '';
    final l = lastName.isNotEmpty ? lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  factory Student.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Student(
      id: doc.id,
      schoolId: d['schoolId'] ?? '',
      firstName: d['firstName'] ?? '',
      lastName: d['lastName'] ?? '',
      classId: d['classId'] ?? '',
      className: d['className'] ?? '',
      gender: Gender.values.firstWhere(
        (g) => g.name == (d['gender'] ?? 'male'),
        orElse: () => Gender.male,
      ),
      dateOfBirth: (d['dateOfBirth'] as Timestamp).toDate(),
      parentPhone: d['parentPhone'],
      parentName: d['parentName'],
      address: d['address'],
      enrolledAt: (d['enrolledAt'] as Timestamp).toDate(),
      isActive: d['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'schoolId': schoolId,
        'firstName': firstName,
        'lastName': lastName,
        'classId': classId,
        'className': className,
        'gender': gender.name,
        'dateOfBirth': Timestamp.fromDate(dateOfBirth),
        'parentPhone': parentPhone,
        'parentName': parentName,
        'address': address,
        'enrolledAt': Timestamp.fromDate(enrolledAt),
        'isActive': isActive,
      };

  Student copyWith({
    String? firstName,
    String? lastName,
    String? classId,
    String? className,
    Gender? gender,
    DateTime? dateOfBirth,
    String? parentPhone,
    String? parentName,
    String? address,
    bool? isActive,
  }) =>
      Student(
        id: id,
        schoolId: schoolId,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        classId: classId ?? this.classId,
        className: className ?? this.className,
        gender: gender ?? this.gender,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        parentPhone: parentPhone ?? this.parentPhone,
        parentName: parentName ?? this.parentName,
        address: address ?? this.address,
        enrolledAt: enrolledAt,
        isActive: isActive ?? this.isActive,
      );
}
