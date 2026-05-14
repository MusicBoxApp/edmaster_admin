import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/teacher.dart';
import '../services/teacher_service.dart';
import 'app_providers.dart';
import 'student_provider.dart' show CrudState, CrudStatus;

export 'student_provider.dart' show CrudState, CrudStatus;

// ─── Service ─────────────────────────────────────────────────────────────────

final teacherServiceProvider =
    Provider<TeacherService>((_) => TeacherService());

// ─── Stream ───────────────────────────────────────────────────────────────────

final teachersProvider = StreamProvider<List<Teacher>>((ref) {
  final schoolId = ref.watch(selectedSchoolIdProvider);
  if (schoolId == null) return const Stream.empty();
  return ref.read(teacherServiceProvider).watchTeachers(schoolId);
});

// ─── Search ───────────────────────────────────────────────────────────────────

final teacherSearchProvider = StateProvider<String>((_) => '');

final filteredTeachersProvider = Provider<AsyncValue<List<Teacher>>>((ref) {
  final teachers = ref.watch(teachersProvider);
  final search = ref.watch(teacherSearchProvider).toLowerCase().trim();

  return teachers.whenData((list) {
    if (search.isEmpty) return list;
    return list.where((t) {
      return t.fullName.toLowerCase().contains(search) ||
          t.email.toLowerCase().contains(search) ||
          t.subjectSummary.toLowerCase().contains(search);
    }).toList();
  });
});

// ─── CRUD notifier ────────────────────────────────────────────────────────────

class TeacherCrudNotifier extends StateNotifier<CrudState> {
  final Ref _ref;

  TeacherCrudNotifier(this._ref) : super(const CrudState());

  TeacherService get _service => _ref.read(teacherServiceProvider);
  String? get _schoolId => _ref.read(selectedSchoolIdProvider);

  Future<bool> addTeacher(Teacher teacher) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _service.addTeacher(teacher);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to add teacher: $e');
      return false;
    }
  }

  Future<bool> updateTeacher(Teacher teacher) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _service.updateTeacher(teacher);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to update teacher: $e');
      return false;
    }
  }

  Future<bool> deleteTeacher(String teacherId) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _service.deleteTeacher(_schoolId!, teacherId);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to remove teacher.');
      return false;
    }
  }

  void reset() => state = const CrudState();
}

final teacherCrudProvider =
    StateNotifierProvider.autoDispose<TeacherCrudNotifier, CrudState>(
  (ref) => TeacherCrudNotifier(ref),
);
