import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/student.dart';
import '../../providers/student_provider.dart';
import '../../widgets/common/em_data_table.dart';
import '../../widgets/common/confirm_delete_dialog.dart';

class StudentsScreen extends ConsumerWidget {
  const StudentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(filteredStudentsProvider);
    final allStudents = ref.watch(studentsProvider);
    final search = ref.watch(studentSearchProvider);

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
                  Text('Students', style: AppTextStyles.h1),
                  const SizedBox(height: 2),
                  allStudents.when(
                    data: (list) => Text(
                      '${list.length} enrolled students',
                      style: AppTextStyles.bodyMedium,
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => context.push('/students/add'),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Student'),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // ── Search + filters ─────────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: _SearchBar(
                value: search,
                onChanged: (v) =>
                    ref.read(studentSearchProvider.notifier).state = v,
              ),
            ),
            const SizedBox(width: 12),
            _ExportButton(),
          ],
        ),

        const SizedBox(height: 16),

        // ── Table ────────────────────────────────────────────────────────
        filtered.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: CircularProgressIndicator(color: AppColors.navy),
            ),
          ),
          error: (e, _) => _ErrorState(message: e.toString()),
          data: (students) => EMDataTable<Student>(
            emptyMessage: search.isNotEmpty
                ? 'No students match "$search"'
                : 'No students yet',
            emptySubtitle: search.isNotEmpty
                ? 'Try a different name or class'
                : 'Add your first student to get started',
            emptyIcon: Icons.people_outline_rounded,
            onRowTap: (s) => context.push('/students/${s.id}'),
            columns: [
              EMColumn(
                label: 'Student',
                builder: (s) => _StudentCell(student: s),
              ),
              EMColumn(
                label: 'Class',
                width: 120,
                builder: (s) => Text(s.className,
                    style: AppTextStyles.bodyMedium),
              ),
              EMColumn(
                label: 'Age',
                width: 60,
                builder: (s) => Text('${s.age}',
                    style: AppTextStyles.bodyMedium),
              ),
              EMColumn(
                label: 'Parent Contact',
                width: 160,
                builder: (s) => s.parentPhone != null
                    ? Row(
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              size: 14, color: AppColors.success),
                          const SizedBox(width: 4),
                          Text(s.parentPhone!,
                              style: AppTextStyles.bodyMedium),
                        ],
                      )
                    : Text('—',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textMuted)),
              ),
              EMColumn(
                label: 'Status',
                width: 90,
                builder: (s) => _StatusBadge(active: s.isActive),
              ),
              EMColumn(
                label: '',
                width: 80,
                builder: (s) => _RowActions(student: s),
              ),
            ],
            rows: students,
          ),
        ),
      ],
    );
  }
}

// ─── Search bar ──────────────────────────────────────────────────────────────

class _SearchBar extends StatefulWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.value, required this.onChanged});

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: _ctrl,
        onChanged: widget.onChanged,
        style: AppTextStyles.bodyLarge.copyWith(fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Search by name, class or phone…',
          hintStyle: AppTextStyles.bodySmall.copyWith(fontSize: 13),
          prefixIcon: const Icon(Icons.search_rounded,
              size: 18, color: AppColors.textMuted),
          suffixIcon: _ctrl.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _ctrl.clear();
                    widget.onChanged('');
                  },
                  child: const Icon(Icons.close_rounded,
                      size: 16, color: AppColors.textMuted),
                )
              : null,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
        ),
      ),
    );
  }
}

// ─── Export button ───────────────────────────────────────────────────────────

class _ExportButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () {}, // CSV export — Phase 2
      icon: const Icon(Icons.download_outlined, size: 16),
      label: const Text('Export'),
    );
  }
}

// ─── Student cell (avatar + name) ────────────────────────────────────────────

class _StudentCell extends StatelessWidget {
  final Student student;
  const _StudentCell({required this.student});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Avatar(student: student),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(student.fullName, style: AppTextStyles.labelLarge),
              if (student.parentName != null)
                Text(
                  'Parent: ${student.parentName}',
                  style: AppTextStyles.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  final Student student;
  const _Avatar({required this.student});

  Color get _color {
    final colors = [
      AppColors.info,
      AppColors.success,
      AppColors.amber,
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
    ];
    return colors[student.fullName.length % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        student.initials,
        style: TextStyle(
          color: _color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ─── Status badge ────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final bool active;
  const _StatusBadge({required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: active ? AppColors.successLight : AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        active ? 'Active' : 'Inactive',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: active ? AppColors.success : AppColors.textMuted,
        ),
      ),
    );
  }
}

// ─── Row action menu ─────────────────────────────────────────────────────────

class _RowActions extends ConsumerWidget {
  final Student student;
  const _RowActions({required this.student});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Edit
        _ActionIconButton(
          icon: Icons.edit_outlined,
          tooltip: 'Edit',
          onTap: () => context.push('/students/${student.id}/edit'),
        ),
        const SizedBox(width: 4),
        // Delete
        _ActionIconButton(
          icon: Icons.delete_outline_rounded,
          tooltip: 'Remove',
          color: AppColors.error,
          onTap: () => ConfirmDeleteDialog.show(
            context,
            title: 'Remove student?',
            message:
                '${student.fullName} will be removed from the active list. '
                'Their attendance history is preserved.',
            confirmLabel: 'Remove',
            onConfirm: () =>
                ref.read(studentCrudProvider.notifier).deleteStudent(student.id),
          ),
        ),
      ],
    );
  }
}

class _ActionIconButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  const _ActionIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = AppColors.textSecondary,
  });

  @override
  State<_ActionIconButton> createState() => _ActionIconButtonState();
}

class _ActionIconButtonState extends State<_ActionIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: _hovered
                  ? widget.color.withOpacity(0.08)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(widget.icon, size: 16, color: widget.color),
          ),
        ),
      ),
    );
  }
}

// ─── Error state ─────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.error, size: 20),
          const SizedBox(width: 12),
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
