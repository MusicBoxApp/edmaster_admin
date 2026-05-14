import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/teacher.dart';
import '../../providers/teacher_provider.dart';
import '../../widgets/common/em_data_table.dart';
import '../../widgets/common/confirm_delete_dialog.dart';

class TeachersScreen extends ConsumerWidget {
  const TeachersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(filteredTeachersProvider);
    final allTeachers = ref.watch(teachersProvider);
    final search = ref.watch(teacherSearchProvider);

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
                  Text('Teachers', style: AppTextStyles.h1),
                  const SizedBox(height: 2),
                  allTeachers.when(
                    data: (list) => Text(
                      '${list.length} active teachers',
                      style: AppTextStyles.bodyMedium,
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => context.push('/teachers/add'),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Teacher'),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // ── Search bar ───────────────────────────────────────────────────
        _SearchBar(
          value: search,
          onChanged: (v) =>
              ref.read(teacherSearchProvider.notifier).state = v,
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
          data: (teachers) => EMDataTable<Teacher>(
            emptyMessage: search.isNotEmpty
                ? 'No teachers match "$search"'
                : 'No teachers yet',
            emptySubtitle: search.isNotEmpty
                ? 'Try searching by name, email or subject'
                : 'Add your first teacher to get started',
            emptyIcon: Icons.school_outlined,
            onRowTap: (t) => context.push('/teachers/${t.id}'),
            columns: [
              EMColumn(
                label: 'Teacher',
                builder: (t) => _TeacherCell(teacher: t),
              ),
              EMColumn(
                label: 'Subjects',
                builder: (t) => _SubjectChips(names: t.subjectNames),
              ),
              EMColumn(
                label: 'Classes',
                width: 160,
                builder: (t) => t.classNames.isEmpty
                    ? Text('—',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textMuted))
                    : Text(
                        t.classSummary,
                        style: AppTextStyles.bodyMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
              EMColumn(
                label: 'Status',
                width: 90,
                builder: (t) => _StatusBadge(active: t.isActive),
              ),
              EMColumn(
                label: '',
                width: 80,
                builder: (t) => _RowActions(teacher: t),
              ),
            ],
            rows: teachers,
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
          hintText: 'Search by name, email or subject…',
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

// ─── Teacher cell ─────────────────────────────────────────────────────────────

class _TeacherCell extends StatelessWidget {
  final Teacher teacher;
  const _TeacherCell({required this.teacher});

  Color get _color {
    final colors = [
      AppColors.navy,
      const Color(0xFF0891B2),
      const Color(0xFF7C3AED),
      const Color(0xFFB45309),
      const Color(0xFF065F46),
    ];
    return colors[teacher.fullName.length % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            teacher.initials,
            style: TextStyle(
              color: _color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(teacher.fullName, style: AppTextStyles.labelLarge),
              Text(
                teacher.email,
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

// ─── Subject chips ────────────────────────────────────────────────────────────

class _SubjectChips extends StatelessWidget {
  final List<String> names;
  const _SubjectChips({required this.names});

  @override
  Widget build(BuildContext context) {
    if (names.isEmpty) {
      return Text('—',
          style: AppTextStyles.bodyMedium
              .copyWith(color: AppColors.textMuted));
    }
    final display = names.take(2).toList();
    final overflow = names.length - 2;
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        ...display.map((name) => Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.infoLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.info,
                ),
              ),
            )),
        if (overflow > 0)
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '+$overflow',
              style: AppTextStyles.bodySmall,
            ),
          ),
      ],
    );
  }
}

// ─── Status badge ─────────────────────────────────────────────────────────────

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

// ─── Row actions ──────────────────────────────────────────────────────────────

class _RowActions extends ConsumerWidget {
  final Teacher teacher;
  const _RowActions({required this.teacher});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _ActionIcon(
          icon: Icons.edit_outlined,
          tooltip: 'Edit',
          onTap: () =>
              context.push('/teachers/${teacher.id}/edit', extra: teacher),
        ),
        const SizedBox(width: 4),
        _ActionIcon(
          icon: Icons.delete_outline_rounded,
          tooltip: 'Remove',
          color: AppColors.error,
          onTap: () => ConfirmDeleteDialog.show(
            context,
            title: 'Remove teacher?',
            message:
                '${teacher.fullName} will be removed. Their timetable slots will be unassigned.',
            confirmLabel: 'Remove',
            onConfirm: () => ref
                .read(teacherCrudProvider.notifier)
                .deleteTeacher(teacher.id),
          ),
        ),
      ],
    );
  }
}

class _ActionIcon extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  const _ActionIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = AppColors.textSecondary,
  });

  @override
  State<_ActionIcon> createState() => _ActionIconState();
}

class _ActionIconState extends State<_ActionIcon> {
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

// ─── Error state ──────────────────────────────────────────────────────────────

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
                style:
                    AppTextStyles.bodyMedium.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
