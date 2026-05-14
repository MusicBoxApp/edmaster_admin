import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/timetable_slot.dart';
import '../../providers/timetable_provider.dart';
import '../../providers/class_subject_provider.dart';
import '../../providers/teacher_provider.dart';
import '../../providers/app_providers.dart';
import '../../widgets/common/confirm_delete_dialog.dart';

class TimetableScreen extends ConsumerWidget {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classesAsync = ref.watch(classesProvider);
    final selectedClassId = ref.watch(timetableClassIdProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──────────────────────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Timetable', style: AppTextStyles.h1),
                  const SizedBox(height: 2),
                  Text('Weekly schedule per class',
                      style: AppTextStyles.bodyMedium),
                ],
              ),
            ),
            // Clear button (only when class selected)
            if (selectedClassId != null)
              OutlinedButton.icon(
                onPressed: () => _confirmClear(context, ref, selectedClassId),
                icon: const Icon(Icons.delete_sweep_outlined,
                    size: 16, color: AppColors.error),
                label: const Text('Clear Timetable',
                    style: TextStyle(color: AppColors.error)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.error.withOpacity(0.4)),
                ),
              ),
          ],
        ),

        const SizedBox(height: 20),

        // ── Class selector ───────────────────────────────────────────────
        classesAsync.when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text('Error: $e'),
          data: (classes) => _ClassSelector(
            classes: classes.map((c) => {'id': c.id, 'name': c.name}).toList(),
            selectedId: selectedClassId,
            onSelect: (id) =>
                ref.read(timetableClassIdProvider.notifier).state = id,
          ),
        ),

        const SizedBox(height: 20),

        // ── Grid ─────────────────────────────────────────────────────────
        if (selectedClassId == null)
          _NoClassSelected()
        else
          _TimetableGrid(classId: selectedClassId),
      ],
    );
  }

  void _confirmClear(
      BuildContext context, WidgetRef ref, String classId) {
    ConfirmDeleteDialog.show(
      context,
      title: 'Clear timetable?',
      message:
          'All slots for this class will be permanently removed. This cannot be undone.',
      confirmLabel: 'Clear All',
      onConfirm: () =>
          ref.read(timetableCrudProvider.notifier).clearTimetable(classId),
    );
  }
}

// ─── Class selector pills ─────────────────────────────────────────────────────

class _ClassSelector extends StatelessWidget {
  final List<Map<String, String>> classes;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  const _ClassSelector({
    required this.classes,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Class', style: AppTextStyles.labelLarge),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: classes.map((c) {
            final selected = c['id'] == selectedId;
            return GestureDetector(
              onTap: () => onSelect(c['id']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? AppColors.navy : AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected ? AppColors.navy : AppColors.border,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: AppColors.navy.withOpacity(0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : [],
                ),
                child: Text(
                  c['name']!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AppColors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─── No class selected state ──────────────────────────────────────────────────

class _NoClassSelected extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 64),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.calendar_today_outlined,
                size: 24, color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          Text('Select a class above', style: AppTextStyles.h3),
          const SizedBox(height: 4),
          Text('The weekly timetable grid will appear here',
              style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}

// ─── Timetable grid ───────────────────────────────────────────────────────────

class _TimetableGrid extends ConsumerWidget {
  final String classId;
  const _TimetableGrid({required this.classId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slotsAsync = ref.watch(timetableSlotsProvider);
    final slotMap = ref.watch(slotMapProvider);

    return slotsAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(48),
          child: CircularProgressIndicator(color: AppColors.navy),
        ),
      ),
      error: (e, _) => Text('Error: $e'),
      data: (_) => Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: IntrinsicWidth(
            child: Column(
              children: [
                // Header row: days
                _GridHeaderRow(),
                // Period rows
                ...defaultPeriods.map((period) => period.isBreak
                    ? _BreakRow(period: period)
                    : _PeriodRow(
                        period: period,
                        slotMap: slotMap,
                        classId: classId,
                      )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Header row ───────────────────────────────────────────────────────────────

class _GridHeaderRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.navy,
        border: Border(bottom: BorderSide(color: AppColors.navyLight)),
      ),
      child: Row(
        children: [
          // Period label column
          _HeaderCell(
            width: 120,
            child: Text('Period',
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.textOnDarkMuted)),
          ),
          // Day columns
          ...List.generate(5, (i) {
            return _HeaderCell(
              width: 160,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    weekdays[i],
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final double width;
  final Widget child;
  const _HeaderCell({required this.width, required this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        child: child,
      ),
    );
  }
}

// ─── Break row ────────────────────────────────────────────────────────────────

class _BreakRow extends StatelessWidget {
  final PeriodDefinition period;
  const _BreakRow({required this.period});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(period.label,
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textMuted)),
                  Text(period.timeRange,
                      style: AppTextStyles.bodySmall
                          .copyWith(fontSize: 10)),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                border: Border(
                  left: BorderSide(color: AppColors.border),
                ),
              ),
              child: Text(
                period.label.toUpperCase(),
                style: AppTextStyles.labelSmall
                    .copyWith(letterSpacing: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Period row ───────────────────────────────────────────────────────────────

class _PeriodRow extends ConsumerWidget {
  final PeriodDefinition period;
  final Map<String, Map<String, TimetableSlot>> slotMap;
  final String classId;

  const _PeriodRow({
    required this.period,
    required this.slotMap,
    required this.classId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          // Period label
          SizedBox(
            width: 120,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(period.label, style: AppTextStyles.labelLarge),
                  Text(period.timeRange,
                      style: AppTextStyles.bodySmall
                          .copyWith(fontSize: 10)),
                ],
              ),
            ),
          ),
          // Day cells
          ...List.generate(5, (i) {
            final day = i + 1;
            final slot = slotMap[day.toString()]?[period.id];
            return _SlotCell(
              slot: slot,
              onTap: () => _openSlotDialog(
                context,
                ref,
                day: day,
                period: period,
                existing: slot,
              ),
              onDelete: slot != null
                  ? () => ref
                      .read(timetableCrudProvider.notifier)
                      .deleteSlot(slot.id)
                  : null,
            );
          }),
        ],
      ),
    );
  }

  void _openSlotDialog(
    BuildContext context,
    WidgetRef ref, {
    required int day,
    required PeriodDefinition period,
    TimetableSlot? existing,
  }) {
    showDialog(
      context: context,
      builder: (_) => _SlotDialog(
        classId: classId,
        day: day,
        period: period,
        existing: existing,
      ),
    );
  }
}

// ─── Slot cell ────────────────────────────────────────────────────────────────

class _SlotCell extends StatefulWidget {
  final TimetableSlot? slot;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const _SlotCell({
    required this.slot,
    required this.onTap,
    this.onDelete,
  });

  @override
  State<_SlotCell> createState() => _SlotCellState();
}

class _SlotCellState extends State<_SlotCell> {
  bool _hovered = false;

  // Subject-based colour
  Color _subjectColor(String subjectCode) {
    final palette = [
      AppColors.info,
      AppColors.success,
      AppColors.amber,
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFF0891B2),
      const Color(0xFF059669),
      const Color(0xFFB45309),
    ];
    return palette[subjectCode.length % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final slot = widget.slot;
    final color =
        slot != null ? _subjectColor(slot.subjectCode) : Colors.transparent;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 160,
          height: 72,
          decoration: BoxDecoration(
            color: slot != null
                ? color.withOpacity(_hovered ? 0.18 : 0.1)
                : _hovered
                    ? AppColors.surface
                    : Colors.transparent,
            border: Border(
              left: BorderSide(color: AppColors.border),
            ),
          ),
          child: slot != null
              ? _FilledCell(
                  slot: slot,
                  color: color,
                  hovered: _hovered,
                  onDelete: widget.onDelete,
                )
              : _EmptyCell(hovered: _hovered),
        ),
      ),
    );
  }
}

class _FilledCell extends StatelessWidget {
  final TimetableSlot slot;
  final Color color;
  final bool hovered;
  final VoidCallback? onDelete;

  const _FilledCell({
    required this.slot,
    required this.color,
    required this.hovered,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Left colour bar
        Positioned(
          left: 0,
          top: 8,
          bottom: 8,
          child: Container(
            width: 3,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(2),
                bottomRight: Radius.circular(2),
              ),
            ),
          ),
        ),
        // Content
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      slot.subjectCode,
                      style: TextStyle(
                        color: color,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                slot.subjectName,
                style: AppTextStyles.labelLarge
                    .copyWith(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 1),
              Text(
                slot.teacherName,
                style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        // Delete button on hover
        if (hovered && onDelete != null)
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onDelete,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.close_rounded,
                    size: 12, color: AppColors.error),
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyCell extends StatelessWidget {
  final bool hovered;
  const _EmptyCell({required this.hovered});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedOpacity(
        opacity: hovered ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 150),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded,
                size: 18, color: AppColors.textMuted),
            Text('Add',
                style: AppTextStyles.bodySmall
                    .copyWith(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

// ─── Slot assignment dialog ───────────────────────────────────────────────────

class _SlotDialog extends ConsumerStatefulWidget {
  final String classId;
  final int day;
  final PeriodDefinition period;
  final TimetableSlot? existing;

  const _SlotDialog({
    required this.classId,
    required this.day,
    required this.period,
    this.existing,
  });

  @override
  ConsumerState<_SlotDialog> createState() => _SlotDialogState();
}

class _SlotDialogState extends ConsumerState<_SlotDialog> {
  String? _subjectId;
  String? _subjectName;
  String? _subjectCode;
  String? _teacherId;
  String? _teacherName;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _subjectId = widget.existing!.subjectId;
      _subjectName = widget.existing!.subjectName;
      _subjectCode = widget.existing!.subjectCode;
      _teacherId = widget.existing!.teacherId;
      _teacherName = widget.existing!.teacherName;
    }
  }

  Future<void> _submit() async {
    if (_subjectId == null || _teacherId == null) return;

    // Get the class name for denormalization
    final classes = ref.read(classesProvider).asData?.value ?? [];
    final cls = classes.firstWhere((c) => c.id == widget.classId,
        orElse: () => classes.first);

    final slot = TimetableSlot(
      id: widget.existing?.id ?? const Uuid().v4(),
      schoolId: ref.read(selectedSchoolIdProvider) ?? '',
      classId: widget.classId,
      className: cls.name,
      subjectId: _subjectId!,
      subjectName: _subjectName!,
      subjectCode: _subjectCode!,
      teacherId: _teacherId!,
      teacherName: _teacherName!,
      dayOfWeek: widget.day,
      periodId: widget.period.id,
      startTime: widget.period.start,
      endTime: widget.period.end,
    );

    final notifier = ref.read(timetableCrudProvider.notifier);
    final success = _isEditing
        ? await notifier.updateSlot(slot)
        : await notifier.addSlot(slot);

    if (success && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final crudState = ref.watch(timetableCrudProvider);
    final subjectsAsync = ref.watch(subjectsProvider);
    final teachersAsync = ref.watch(teachersProvider);
    final canSave = _subjectId != null && _teacherId != null;

    return Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      backgroundColor: AppColors.white,
      child: SizedBox(
        width: 440,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.amberLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${weekdays[widget.day - 1]} · ${widget.period.label}',
                      style: const TextStyle(
                        color: AppColors.amberDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(widget.period.timeRange,
                      style: AppTextStyles.bodySmall),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded,
                        size: 18, color: AppColors.textMuted),
                  ),
                ],
              ),

              const SizedBox(height: 4),
              Text(
                _isEditing ? 'Edit Slot' : 'Assign Slot',
                style: AppTextStyles.h2,
              ),

              const SizedBox(height: 20),

              // Error
              if (crudState.hasError) ...[
                _ErrorBanner(message: crudState.errorMessage!),
                const SizedBox(height: 16),
              ],

              // Subject dropdown
              _LabeledField(
                label: 'Subject',
                required: true,
                child: subjectsAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) =>
                      const Text('Could not load subjects'),
                  data: (subjects) =>
                      DropdownButtonFormField<String>(
                    value: _subjectId,
                    hint: const Text('Select subject'),
                    onChanged: (id) {
                      if (id == null) return;
                      final sub =
                          subjects.firstWhere((s) => s.id == id);
                      setState(() {
                        _subjectId = id;
                        _subjectName = sub.name;
                        _subjectCode = sub.code;
                      });
                    },
                    items: subjects
                        .map((s) => DropdownMenuItem(
                              value: s.id,
                              child: Text('${s.code} – ${s.name}'),
                            ))
                        .toList(),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Teacher dropdown
              _LabeledField(
                label: 'Teacher',
                required: true,
                child: teachersAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) =>
                      const Text('Could not load teachers'),
                  data: (teachers) =>
                      DropdownButtonFormField<String>(
                    value: _teacherId,
                    hint: const Text('Select teacher'),
                    onChanged: (id) {
                      if (id == null) return;
                      final teacher =
                          teachers.firstWhere((t) => t.id == id);
                      setState(() {
                        _teacherId = id;
                        _teacherName = teacher.fullName;
                      });
                    },
                    items: teachers
                        .map((t) => DropdownMenuItem(
                              value: t.id,
                              child: Text(t.fullName),
                            ))
                        .toList(),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed:
                          (!canSave || crudState.isLoading)
                              ? null
                              : _submit,
                      child: crudState.isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white))
                          : Text(
                              _isEditing ? 'Save Changes' : 'Assign'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shared helpers ───────────────────────────────────────────────────────────

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  final bool required;
  const _LabeledField(
      {required this.label, required this.child, this.required = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Text(label, style: AppTextStyles.labelLarge),
          if (required)
            const Text(' *',
                style: TextStyle(color: AppColors.error, fontSize: 13)),
        ]),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 16, color: AppColors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
