import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/student.dart';
import '../services/student_service.dart';
import 'app_providers.dart';

// ─── Service ─────────────────────────────────────────────────────────────────

final studentServiceProvider =
    Provider<StudentService>((_) => StudentService());

// ─── Stream of students for current school ───────────────────────────────────

final studentsProvider = StreamProvider<List<Student>>((ref) {
  final schoolId = ref.watch(selectedSchoolIdProvider);
  if (schoolId == null) return const Stream.empty();
  return ref.read(studentServiceProvider).watchStudents(schoolId);
});

// ─── Search / filter state ───────────────────────────────────────────────────

final studentSearchProvider = StateProvider<String>((_) => '');
final studentClassFilterProvider = StateProvider<String?>((_) => null);

// ─── Filtered students (derived) ─────────────────────────────────────────────

final filteredStudentsProvider = Provider<AsyncValue<List<Student>>>((ref) {
  final students = ref.watch(studentsProvider);
  final search = ref.watch(studentSearchProvider).toLowerCase().trim();
  final classFilter = ref.watch(studentClassFilterProvider);

  return students.whenData((list) {
    return list.where((s) {
      final matchesSearch = search.isEmpty ||
          s.fullName.toLowerCase().contains(search) ||
          s.className.toLowerCase().contains(search) ||
          (s.parentPhone ?? '').contains(search);
      final matchesClass =
          classFilter == null || s.classId == classFilter;
      return matchesSearch && matchesClass;
    }).toList();
  });
});

// ─── CRUD notifier ───────────────────────────────────────────────────────────

enum CrudStatus { idle, loading, success, error }

class CrudState {
  final CrudStatus status;
  final String? errorMessage;

  const CrudState({
    this.status = CrudStatus.idle,
    this.errorMessage,
  });

  bool get isLoading => status == CrudStatus.loading;
  bool get isSuccess => status == CrudStatus.success;
  bool get hasError => status == CrudStatus.error;
}

class StudentCrudNotifier extends StateNotifier<CrudState> {
  final Ref _ref;

  StudentCrudNotifier(this._ref) : super(const CrudState());

  StudentService get _service => _ref.read(studentServiceProvider);
  String? get _schoolId => _ref.read(selectedSchoolIdProvider);

  Future<bool> addStudent(Student student) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _service.addStudent(student);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
        status: CrudStatus.error,
        errorMessage: 'Failed to add student: ${e.toString()}',
      );
      return false;
    }
  }

  Future<bool> updateStudent(Student student) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _service.updateStudent(student);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
        status: CrudStatus.error,
        errorMessage: 'Failed to update student: ${e.toString()}',
      );
      return false;
    }
  }

  Future<bool> deleteStudent(String studentId) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _service.deleteStudent(_schoolId!, studentId);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
        status: CrudStatus.error,
        errorMessage: 'Failed to remove student.',
      );
      return false;
    }
  }

  void reset() => state = const CrudState();
}

final studentCrudProvider =
    StateNotifierProvider.autoDispose<StudentCrudNotifier, CrudState>(
  (ref) => StudentCrudNotifier(ref),
);
