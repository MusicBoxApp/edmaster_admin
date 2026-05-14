import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/class_model.dart';
import '../models/subject.dart';
import '../services/class_subject_service.dart';
import 'app_providers.dart';
import 'student_provider.dart' show CrudState, CrudStatus;

export 'student_provider.dart' show CrudState, CrudStatus;

// ═════════════════════════════════════════════════════════════════════════════
// CLASSES
// ═════════════════════════════════════════════════════════════════════════════

final classServiceProvider = Provider<ClassService>((_) => ClassService());

final classesProvider = StreamProvider<List<ClassModel>>((ref) {
  final schoolId = ref.watch(selectedSchoolIdProvider);
  if (schoolId == null) return const Stream.empty();
  return ref.read(classServiceProvider).watchClasses(schoolId);
});

final classSearchProvider = StateProvider<String>((_) => '');

final filteredClassesProvider =
    Provider<AsyncValue<List<ClassModel>>>((ref) {
  final classes = ref.watch(classesProvider);
  final search = ref.watch(classSearchProvider).toLowerCase().trim();
  return classes.whenData((list) {
    if (search.isEmpty) return list;
    return list
        .where((c) =>
            c.name.toLowerCase().contains(search) ||
            c.grade.toLowerCase().contains(search) ||
            (c.classTeacherName ?? '').toLowerCase().contains(search))
        .toList();
  });
});

class ClassCrudNotifier extends StateNotifier<CrudState> {
  final Ref _ref;
  ClassCrudNotifier(this._ref) : super(const CrudState());

  ClassService get _svc => _ref.read(classServiceProvider);
  String? get _schoolId => _ref.read(selectedSchoolIdProvider);

  Future<bool> addClass(ClassModel cls) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _svc.addClass(cls);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to add class: $e');
      return false;
    }
  }

  Future<bool> updateClass(ClassModel cls) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _svc.updateClass(cls);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to update class: $e');
      return false;
    }
  }

  Future<bool> deleteClass(String classId) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _svc.deleteClass(_schoolId!, classId);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to remove class.');
      return false;
    }
  }

  void reset() => state = const CrudState();
}

final classCrudProvider =
    StateNotifierProvider.autoDispose<ClassCrudNotifier, CrudState>(
        (ref) => ClassCrudNotifier(ref));

// ═════════════════════════════════════════════════════════════════════════════
// SUBJECTS
// ═════════════════════════════════════════════════════════════════════════════

final subjectServiceProvider =
    Provider<SubjectService>((_) => SubjectService());

final subjectsProvider = StreamProvider<List<Subject>>((ref) {
  final schoolId = ref.watch(selectedSchoolIdProvider);
  if (schoolId == null) return const Stream.empty();
  return ref.read(subjectServiceProvider).watchSubjects(schoolId);
});

final subjectSearchProvider = StateProvider<String>((_) => '');

final filteredSubjectsProvider =
    Provider<AsyncValue<List<Subject>>>((ref) {
  final subjects = ref.watch(subjectsProvider);
  final search = ref.watch(subjectSearchProvider).toLowerCase().trim();
  return subjects.whenData((list) {
    if (search.isEmpty) return list;
    return list
        .where((s) =>
            s.name.toLowerCase().contains(search) ||
            s.code.toLowerCase().contains(search))
        .toList();
  });
});

class SubjectCrudNotifier extends StateNotifier<CrudState> {
  final Ref _ref;
  SubjectCrudNotifier(this._ref) : super(const CrudState());

  SubjectService get _svc => _ref.read(subjectServiceProvider);
  String? get _schoolId => _ref.read(selectedSchoolIdProvider);

  Future<bool> addSubject(Subject subject) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _svc.addSubject(subject);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to add subject: $e');
      return false;
    }
  }

  Future<bool> updateSubject(Subject subject) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _svc.updateSubject(subject);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to update subject: $e');
      return false;
    }
  }

  Future<bool> deleteSubject(String subjectId) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _svc.deleteSubject(_schoolId!, subjectId);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to remove subject.');
      return false;
    }
  }

  void reset() => state = const CrudState();
}

final subjectCrudProvider =
    StateNotifierProvider.autoDispose<SubjectCrudNotifier, CrudState>(
        (ref) => SubjectCrudNotifier(ref));
