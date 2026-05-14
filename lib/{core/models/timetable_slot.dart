import 'package:cloud_firestore/cloud_firestore.dart';

class TimetableSlot {
  final String id;
  final String schoolId;
  final String classId;
  final String className;     // denormalized
  final String subjectId;
  final String subjectName;   // denormalized
  final String subjectCode;   // denormalized
  final String teacherId;
  final String teacherName;   // denormalized
  final int dayOfWeek;        // 1=Mon … 5=Fri
  final String periodId;      // links to a PeriodDefinition
  final String startTime;     // "08:00"
  final String endTime;       // "09:00"

  const TimetableSlot({
    required this.id,
    required this.schoolId,
    required this.classId,
    required this.className,
    required this.subjectId,
    required this.subjectName,
    required this.subjectCode,
    required this.teacherId,
    required this.teacherName,
    required this.dayOfWeek,
    required this.periodId,
    required this.startTime,
    required this.endTime,
  });

  factory TimetableSlot.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return TimetableSlot(
      id: doc.id,
      schoolId: d['schoolId'] ?? '',
      classId: d['classId'] ?? '',
      className: d['className'] ?? '',
      subjectId: d['subjectId'] ?? '',
      subjectName: d['subjectName'] ?? '',
      subjectCode: d['subjectCode'] ?? '',
      teacherId: d['teacherId'] ?? '',
      teacherName: d['teacherName'] ?? '',
      dayOfWeek: d['dayOfWeek'] ?? 1,
      periodId: d['periodId'] ?? '',
      startTime: d['startTime'] ?? '',
      endTime: d['endTime'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'schoolId': schoolId,
        'classId': classId,
        'className': className,
        'subjectId': subjectId,
        'subjectName': subjectName,
        'subjectCode': subjectCode,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'dayOfWeek': dayOfWeek,
        'periodId': periodId,
        'startTime': startTime,
        'endTime': endTime,
      };
}

/// A named period in the school day (e.g. "Period 1  08:00–09:00")
class PeriodDefinition {
  final String id;      // e.g. "p1"
  final String label;   // e.g. "Period 1"
  final String start;   // "08:00"
  final String end;     // "09:00"
  final bool isBreak;

  const PeriodDefinition({
    required this.id,
    required this.label,
    required this.start,
    required this.end,
    this.isBreak = false,
  });

  String get timeRange => '$start – $end';
}

/// Default Zambian school timetable periods
const List<PeriodDefinition> defaultPeriods = [
  PeriodDefinition(id: 'p1', label: 'Period 1', start: '07:30', end: '08:25'),
  PeriodDefinition(id: 'p2', label: 'Period 2', start: '08:25', end: '09:20'),
  PeriodDefinition(id: 'p3', label: 'Period 3', start: '09:20', end: '10:15'),
  PeriodDefinition(id: 'brk', label: 'Break',   start: '10:15', end: '10:35', isBreak: true),
  PeriodDefinition(id: 'p4', label: 'Period 4', start: '10:35', end: '11:30'),
  PeriodDefinition(id: 'p5', label: 'Period 5', start: '11:30', end: '12:25'),
  PeriodDefinition(id: 'p6', label: 'Period 6', start: '12:25', end: '13:20'),
  PeriodDefinition(id: 'lun', label: 'Lunch',   start: '13:20', end: '14:00', isBreak: true),
  PeriodDefinition(id: 'p7', label: 'Period 7', start: '14:00', end: '14:55'),
  PeriodDefinition(id: 'p8', label: 'Period 8', start: '14:55', end: '15:50'),
];

const List<String> weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
