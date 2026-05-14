import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/teacher.dart';
import '../../providers/teacher_provider.dart';
import '../../widgets/common/confirm_delete_dialog.dart';

class TeacherDetailScreen extends ConsumerWidget {
  final String teacherId;
  const TeacherDetailScreen({required this.teacherId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teachersAsync = ref.watch(teachersProvider);

    return teachersAsync.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.navy)),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (teachers) {
        final teacher = teachers.cast<Teacher?>().firstWhere(
              (t) => t?.id == teacherId,
              orElse: () => null,
            );
        if (teacher == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_off_outlined,
                    size: 40, color: AppColors.textMuted),
                const SizedBox(height: 12),
                Text('Teacher not found', style: AppTextStyles.h3),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.go('/teachers'),
                  child: const Text('Back to Teachers'),
                ),
              ],
            ),
          );
        }
        return _DetailContent(teacher: teacher);
      },
    );
  }
}

class _DetailContent extends ConsumerWidget {
  final Teacher teacher;
  const _DetailContent({required this.teacher});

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
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──────────────────────────────────────────────────────────
        Row(
          children: [
            IconButton(
              onPressed: () => context.go('/teachers'),
              icon: const Icon(Icons.arrow_back_rounded),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Text(teacher.fullName, style: AppTextStyles.h1)),
            OutlinedButton.icon(
              onPressed: () => context.push(
                  '/teachers/${teacher.id}/edit',
                  extra: teacher),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () => ConfirmDeleteDialog.show(
                context,
                title: 'Remove teacher?',
                message:
                    '${teacher.fullName} will be removed. Timetable slots will be unassigned.',
                confirmLabel: 'Remove',
                onConfirm: () async {
                  await ref
                      .read(teacherCrudProvider.notifier)
                      .deleteTeacher(teacher.id);
                  if (context.mounted) context.go('/teachers');
                },
              ),
              icon: const Icon(Icons.delete_outline_rounded,
                  size: 16, color: AppColors.error),
              label: const Text('Remove',
                  style: TextStyle(color: AppColors.error)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                    color: AppColors.error.withOpacity(0.4)),
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        LayoutBuilder(builder: (context, constraints) {
          final isWide = constraints.maxWidth > 700;
          return isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        flex: 2,
                        child: _ProfileCard(
                            teacher: teacher, color: _color)),
                    const SizedBox(width: 16),
                    Expanded(
                        flex: 3,
                        child: _DetailsColumn(teacher: teacher)),
                  ],
                )
              : Column(
                  children: [
                    _ProfileCard(teacher: teacher, color: _color),
                    const SizedBox(height: 16),
                    _DetailsColumn(teacher: teacher),
                  ],
                );
        }),
      ],
    );
  }
}

// ─── Profile card ─────────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  final Teacher teacher;
  final Color color;
  const _ProfileCard({required this.teacher, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: Text(
              teacher.initials,
              style: TextStyle(
                color: color,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(teacher.fullName, style: AppTextStyles.h2),
          if (teacher.qualification != null) ...[
            const SizedBox(height: 4),
            Text(teacher.qualification!,
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center),
          ],
          const SizedBox(height: 20),
          const Divider(color: AppColors.divider),
          const SizedBox(height: 12),
          _InfoRow(icon: Icons.email_outlined, label: 'Email', value: teacher.email),
          _InfoRow(icon: Icons.phone_outlined, label: 'Phone', value: teacher.phone.isNotEmpty ? '+${teacher.phone}' : '—'),
          if (teacher.joinedAt != null)
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Joined',
              value: DateFormat('d MMM yyyy').format(teacher.joinedAt!),
            ),
          _InfoRow(
            icon: Icons.class_outlined,
            label: 'Classes',
            value: '${teacher.classIds.length}',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Text(label, style: AppTextStyles.bodySmall),
          const Spacer(),
          Flexible(
            child: Text(value,
                style: AppTextStyles.labelMedium,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

// ─── Details column ───────────────────────────────────────────────────────────

class _DetailsColumn extends StatelessWidget {
  final Teacher teacher;
  const _DetailsColumn({required this.teacher});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Subjects
        _SectionCard(
          title: 'Subjects',
          icon: Icons.book_outlined,
          child: teacher.subjectNames.isEmpty
              ? Text('No subjects assigned',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textMuted))
              : Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: teacher.subjectNames
                      .map((name) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.infoLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.info,
                              ),
                            ),
                          ))
                      .toList(),
                ),
        ),

        const SizedBox(height: 16),

        // Classes
        _SectionCard(
          title: 'Assigned Classes',
          icon: Icons.class_outlined,
          child: teacher.classNames.isEmpty
              ? Text('No classes assigned',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textMuted))
              : Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: teacher.classNames
                      .map((name) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.amberLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.amberDark,
                              ),
                            ),
                          ))
                      .toList(),
                ),
        ),

        const SizedBox(height: 16),

        // Timetable placeholder
        _SectionCard(
          title: 'Timetable',
          icon: Icons.calendar_today_outlined,
          trailing: TextButton(
            onPressed: () {},
            child: const Text('View full timetable'),
          ),
          child: Text(
            'Timetable module coming soon',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.navy),
              const SizedBox(width: 8),
              Text(title, style: AppTextStyles.h3),
              if (trailing != null) ...[
                const Spacer(),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
