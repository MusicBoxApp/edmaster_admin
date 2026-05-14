import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/school.dart';
// AuthState and authProvider now live in auth_provider.dart
export 'auth_provider.dart';

// ─── Schools ─────────────────────────────────────────────────────────────────

// Mock data — replace with Firestore stream once Firebase is live
final schoolsProvider = Provider<List<School>>((ref) {
  return [
    School(id: 'school_001', name: 'Lusaka Academy',      location: 'Lusaka', isActive: true, createdAt: DateTime(2023, 1, 1)),
    School(id: 'school_002', name: 'Ndola Central School', location: 'Ndola',  isActive: true, createdAt: DateTime(2023, 3, 15)),
    School(id: 'school_003', name: 'Kitwe Primary',        location: 'Kitwe',  isActive: true, createdAt: DateTime(2023, 6, 1)),
  ];
});

// Currently selected school ID
final selectedSchoolIdProvider = StateProvider<String?>((ref) {
  final schools = ref.watch(schoolsProvider);
  return schools.isNotEmpty ? schools.first.id : null;
});

// Derived: full School object
final selectedSchoolProvider = Provider<School?>((ref) {
  final schoolId = ref.watch(selectedSchoolIdProvider);
  final schools  = ref.watch(schoolsProvider);
  if (schoolId == null) return null;
  try { return schools.firstWhere((s) => s.id == schoolId); }
  catch (_) { return null; }
});
