import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/timetable_slot.dart';
import '../services/timetable_service.dart';
import 'app_providers.dart';
import 'student_provider.dart' show CrudState, CrudStatus;

export 'student_provider.dart' show CrudState, CrudStatus;

// ─── Service ─────────────────────────────────────────────────────────────────

final timetableServiceProvider =
    Provider<TimetableService>((_) => TimetableService());

// ─── Selected class for timetable view ───────────────────────────────────────

final timetableClassIdProvider = StateProvider<String?>((_) => null);

// ─── Slots stream for selected class ─────────────────────────────────────────

final timetableSlotsProvider = StreamProvider<List<TimetableSlot>>((ref) {
  final schoolId = ref.watch(selectedSchoolIdProvider);
  final classId = ref.watch(timetableClassIdProvider);
  if (schoolId == null || classId == null) return const Stream.empty();
  return ref.read(timetableServiceProvider).watchSlots(schoolId, classId);
});

// ─── Derived: slot lookup map [dayOfWeek][periodId] → TimetableSlot? ─────────

final slotMapProvider =
    Provider<Map<String, Map<String, TimetableSlot>>>((ref) {
  final slotsAsync = ref.watch(timetableSlotsProvider);
  final slots = slotsAsync.asData?.value ?? [];

  // map[dayOfWeek.toString()][periodId] = slot
  final map = <String, Map<String, TimetableSlot>>{};
  for (final slot in slots) {
    final dayKey = slot.dayOfWeek.toString();
    map[dayKey] ??= {};
    map[dayKey]![slot.periodId] = slot;
  }
  return map;
});

// ─── CRUD notifier ────────────────────────────────────────────────────────────

class TimetableCrudNotifier extends StateNotifier<CrudState> {
  final Ref _ref;
  TimetableCrudNotifier(this._ref) : super(const CrudState());

  TimetableService get _svc => _ref.read(timetableServiceProvider);
  String? get _schoolId => _ref.read(selectedSchoolIdProvider);

  Future<bool> addSlot(TimetableSlot slot) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      // Conflict check: is teacher already assigned this period?
      final busy = await _svc.isTeacherBusy(
        schoolId: _schoolId!,
        teacherId: slot.teacherId,
        dayOfWeek: slot.dayOfWeek,
        periodId: slot.periodId,
      );
      if (busy) {
        state = const CrudState(
          status: CrudStatus.error,
          errorMessage:
              'This teacher already has a class at this time. Choose a different teacher or period.',
        );
        return false;
      }
      await _svc.addSlot(slot);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to save slot: $e');
      return false;
    }
  }

  Future<bool> updateSlot(TimetableSlot slot) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      final busy = await _svc.isTeacherBusy(
        schoolId: _schoolId!,
        teacherId: slot.teacherId,
        dayOfWeek: slot.dayOfWeek,
        periodId: slot.periodId,
        excludeSlotId: slot.id,
      );
      if (busy) {
        state = const CrudState(
          status: CrudStatus.error,
          errorMessage:
              'This teacher is already assigned elsewhere at this time.',
        );
        return false;
      }
      await _svc.updateSlot(slot);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to update slot: $e');
      return false;
    }
  }

  Future<bool> deleteSlot(String slotId) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _svc.deleteSlot(_schoolId!, slotId);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to remove slot.');
      return false;
    }
  }

  Future<bool> clearTimetable(String classId) async {
    state = const CrudState(status: CrudStatus.loading);
    try {
      await _svc.clearClassTimetable(_schoolId!, classId);
      state = const CrudState(status: CrudStatus.success);
      return true;
    } catch (e) {
      state = CrudState(
          status: CrudStatus.error,
          errorMessage: 'Failed to clear timetable.');
      return false;
    }
  }

  void reset() => state = const CrudState();
}

final timetableCrudProvider =
    StateNotifierProvider.autoDispose<TimetableCrudNotifier, CrudState>(
        (ref) => TimetableCrudNotifier(ref));
