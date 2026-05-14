import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/student.dart';
import '../../providers/student_provider.dart';
import '../../widgets/common/confirm_delete_dialog.dart';

class StudentDetailScreen extends ConsumerWidget {
  final String studentId;

  const StudentDetailScreen({required this.studentId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(studentsProvider);

    return studentsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.navy),
      ),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (students) {
        final student = students.cast<Student?>().firstWhere(
              (s) => s?.id == studentId,
              orElse: () => null,
            );
        if (student == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_off_outlined,
                    size: 40, color: AppColors.textMuted),
                const SizedBox(height: 12),
                Text('Student not found', style: AppTextStyles.h3),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.go('/students'),
                  child: const Text('Back to Students'),
                ),
              ],
            ),
          );
        }
        return _DetailContent(student: student);
      },
    );
  }
}

class _DetailContent extends ConsumerWidget {
  final Student student;
  const _DetailContent({required this.student});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──────────────────────────────────────────────────────────
        Row(
          children: [
            IconButton(
              onPressed: () => context.go('/students'),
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
              child: Text(student.fullName, style: AppTextStyles.h1),
            ),
            OutlinedButton.icon(
              onPressed: () =>
                  context.push('/students/${student.id}/edit'),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () => ConfirmDeleteDialog.show(
                context,
                title: 'Remove student?',
                message:
                    '${student.fullName} will be removed from the active list. '
                    'Attendance history is preserved.',
                confirmLabel: 'Remove',
                onConfirm: () async {
                  await ref
                      .read(studentCrudProvider.notifier)
                      .deleteStudent(student.id);
                  if (context.mounted) context.go('/students');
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
                    Expanded(flex: 2, child: _ProfileCard(student: student)),
                    const SizedBox(width: 16),
                    Expanded(
                        flex: 3, child: _DetailsColumn(student: student)),
                  ],
                )
              : Column(
                  children: [
                    _ProfileCard(student: student),
                    const SizedBox(height: 16),
                    _DetailsColumn(student: student),
                  ],
                );
        }),
      ],
    );
  }
}

// ─── Profile card (left) ──────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  final Student student;
  const _ProfileCard({required this.student});

  Color get _avatarColor {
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
              color: _avatarColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: Text(
              student.initials,
              style: TextStyle(
                color: _avatarColor,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(student.fullName, style: AppTextStyles.h2),
          const SizedBox(height: 4),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.amberLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              student.className,
              style: const TextStyle(
                color: AppColors.amberDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Divider(color: AppColors.divider),
          const SizedBox(height: 16),
          _InfoRow(
            icon: Icons.cake_outlined,
            label: 'Age',
            value: '${student.age} years old',
          ),
          _InfoRow(
            icon: Icons.wc_outlined,
            label: 'Gender',
            value: student.gender.name[0].toUpperCase() +
                student.gender.name.substring(1),
          ),
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Date of Birth',
            value: DateFormat('d MMM yyyy').format(student.dateOfBirth),
          ),
          _InfoRow(
            icon: Icons.school_outlined,
            label: 'Enrolled',
            value: DateFormat('MMM yyyy').format(student.enrolledAt),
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

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Text(label, style: AppTextStyles.bodySmall),
          const Spacer(),
          Text(value, style: AppTextStyles.labelMedium),
        ],
      ),
    );
  }
}

// ─── Details column (right) ───────────────────────────────────────────────────

class _DetailsColumn extends StatelessWidget {
  final Student student;
  const _DetailsColumn({required this.student});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Parent/guardian card
        _SectionCard(
          title: 'Parent / Guardian',
          icon: Icons.family_restroom_outlined,
          children: [
            if (student.parentName != null)
              _DetailRow(
                  label: 'Name', value: student.parentName!),
            if (student.parentPhone != null)
              _DetailRow(
                label: 'WhatsApp',
                value: student.parentPhone!,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_outline_outlined,
                          size: 12, color: AppColors.success),
                      SizedBox(width: 4),
                      Text(
                        'Active',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.success),
                      ),
                    ],
                  ),
                ),
              ),
            if (student.parentPhone == null && student.parentName == null)
              Text('No parent contact recorded',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textMuted)),
            if (student.address != null)
              _DetailRow(label: 'Address', value: student.address!),
          ],
        ),

        const SizedBox(height: 16),

        // Attendance placeholder
        _SectionCard(
          title: 'Attendance',
          icon: Icons.fact_check_outlined,
          trailing: TextButton(
            onPressed: () {},
            child: const Text('View full report'),
          ),
          children: [
            _AttendanceSummary(),
          ],
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final Widget? trailing;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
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
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;

  const _DetailRow({
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: AppTextStyles.bodySmall),
          ),
          Expanded(
            child: Text(value, style: AppTextStyles.labelLarge),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _AttendanceSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Placeholder until attendance module is built
    return Row(
      children: [
        _AttendanceStat(label: 'Present', value: '87', color: AppColors.success),
        const SizedBox(width: 16),
        _AttendanceStat(label: 'Absent', value: '5', color: AppColors.error),
        const SizedBox(width: 16),
        _AttendanceStat(label: 'Rate', value: '95%', color: AppColors.info),
      ],
    );
  }
}

class _AttendanceStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _AttendanceStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
