import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/school.dart';
import '../../providers/app_providers.dart';

class SchoolSelector extends ConsumerWidget {
  const SchoolSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schools = ref.watch(schoolsProvider);
    final selectedId = ref.watch(selectedSchoolIdProvider);
    final selected = ref.watch(selectedSchoolProvider);

    if (schools.isEmpty) return const SizedBox.shrink();

    return PopupMenuButton<String>(
      initialValue: selectedId,
      onSelected: (id) => ref.read(selectedSchoolIdProvider.notifier).state = id,
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.border),
      ),
      color: AppColors.white,
      elevation: 4,
      shadowColor: Colors.black12,
      itemBuilder: (_) => schools.map((school) {
        final isSelected = school.id == selectedId;
        return PopupMenuItem<String>(
          value: school.id,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              _SchoolAvatar(school: school, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(school.name, style: AppTextStyles.labelLarge),
                    Text(school.location, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_rounded,
                    size: 16, color: AppColors.navy),
            ],
          ),
        );
      }).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected != null) ...[
              _SchoolAvatar(school: selected, size: 24),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(selected.name,
                      style: AppTextStyles.labelLarge
                          .copyWith(fontSize: 12)),
                  Text(selected.location,
                      style: AppTextStyles.bodySmall
                          .copyWith(fontSize: 10)),
                ],
              ),
              const SizedBox(width: 6),
            ],
            const Icon(Icons.unfold_more_rounded,
                size: 16, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _SchoolAvatar extends StatelessWidget {
  final School school;
  final double size;

  const _SchoolAvatar({required this.school, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.navyLight,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      alignment: Alignment.center,
      child: Text(
        school.initials,
        style: TextStyle(
          color: AppColors.white,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
