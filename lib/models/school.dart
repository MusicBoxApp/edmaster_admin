import 'package:cloud_firestore/cloud_firestore.dart';

class School {
  final String id;
  final String name;
  final String location;
  final String? logoUrl;
  final bool isActive;
  final DateTime createdAt;

  const School({
    required this.id,
    required this.name,
    required this.location,
    this.logoUrl,
    required this.isActive,
    required this.createdAt,
  });

  factory School.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return School(
      id: doc.id,
      name: data['name'] ?? '',
      location: data['location'] ?? '',
      logoUrl: data['logoUrl'],
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'location': location,
        'logoUrl': logoUrl,
        'isActive': isActive,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  School copyWith({
    String? name,
    String? location,
    String? logoUrl,
    bool? isActive,
  }) =>
      School(
        id: id,
        name: name ?? this.name,
        location: location ?? this.location,
        logoUrl: logoUrl ?? this.logoUrl,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
      );

  /// Initials for avatar fallback (e.g. "Lusaka Academy" → "LA")
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length.clamp(0, 2)).toUpperCase();
  }
}
