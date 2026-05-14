import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/app_providers.dart';
import '../../widgets/dashboard/stat_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final school = ref.watch(selectedSchoolProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Page header
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dashboard', style: AppTextStyles.h1),
                  const SizedBox(height: 2),
                  Text(
                    school != null
                        ? '${school.name} · ${school.location}'
                        : 'Select a school to get started',
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
            // Quick actions
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.campaign_outlined, size: 16),
              label: const Text('Send Announcement'),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Stats grid
        LayoutBuilder(builder: (context, constraints) {
          final crossAxis = constraints.maxWidth > 900
              ? 4
              : constraints.maxWidth > 600
                  ? 2
                  : 1;
          return GridView.count(
            crossAxisCount: crossAxis,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: const [
              StatCard(
                label: 'Total Students',
                value: '1,248',
                icon: Icons.people_rounded,
                iconColor: AppColors.info,
                iconBg: AppColors.infoLight,
                trend: '+24',
                trendUp: true,
              ),
              StatCard(
                label: 'Teachers',
                value: '64',
                icon: Icons.school_rounded,
                iconColor: AppColors.success,
                iconBg: AppColors.successLight,
                trend: '+2',
                trendUp: true,
              ),
              StatCard(
                label: 'Classes',
                value: '32',
                icon: Icons.class_rounded,
                iconColor: AppColors.amber,
                iconBg: AppColors.amberLight,
              ),
              StatCard(
                label: 'Avg Attendance',
                value: '91%',
                icon: Icons.fact_check_rounded,
                iconColor: AppColors.success,
                iconBg: AppColors.successLight,
                trend: '2%',
                trendUp: false,
              ),
            ],
          );
        }),

        const SizedBox(height: 24),

        // Two column row
        LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth > 800) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _RecentActivityCard()),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: _QuickLinksCard()),
              ],
            );
          }
          return Column(
            children: [
              _RecentActivityCard(),
              const SizedBox(height: 16),
              _QuickLinksCard(),
            ],
          );
        }),
      ],
    );
  }
}

// ─── Recent Activity ─────────────────────────────────────────────────────────

class _RecentActivityCard extends StatelessWidget {
  final List<_ActivityItem> items = const [
    _ActivityItem(
      icon: Icons.person_add_outlined,
      iconColor: AppColors.info,
      iconBg: AppColors.infoLight,
      title: '3 new students enrolled',
      subtitle: 'Grade 8 · Added by Admin',
      time: '10 min ago',
    ),
    _ActivityItem(
      icon: Icons.fact_check_outlined,
      iconColor: AppColors.success,
      iconBg: AppColors.successLight,
      title: 'Attendance marked for 8A',
      subtitle: 'Mr. Mwale · 28 present, 2 absent',
      time: '1 hr ago',
    ),
    _ActivityItem(
      icon: Icons.campaign_outlined,
      iconColor: AppColors.amber,
      iconBg: AppColors.amberLight,
      title: 'Announcement sent to parents',
      subtitle: 'Sports Day — 14 April',
      time: '2 hrs ago',
    ),
    _ActivityItem(
      icon: Icons.edit_calendar_outlined,
      iconColor: AppColors.info,
      iconBg: AppColors.infoLight,
      title: 'Timetable updated for Term 2',
      subtitle: 'All grades',
      time: 'Yesterday',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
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
              Text('Recent Activity', style: AppTextStyles.h3),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((item) => _ActivityRow(item: item)),
        ],
      ),
    );
  }
}

class _ActivityItem {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String time;

  const _ActivityItem({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.time,
  });
}

class _ActivityRow extends StatelessWidget {
  final _ActivityItem item;

  const _ActivityRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: item.iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(item.icon, size: 16, color: item.iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppTextStyles.labelLarge),
                const SizedBox(height: 2),
                Text(item.subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          Text(item.time, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

// ─── Quick Links ─────────────────────────────────────────────────────────────

class _QuickLinksCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Actions', style: AppTextStyles.h3),
          const SizedBox(height: 16),
          _QuickAction(
            icon: Icons.person_add_outlined,
            label: 'Add Student',
            onTap: () {},
          ),
          _QuickAction(
            icon: Icons.school_outlined,
            label: 'Add Teacher',
            onTap: () {},
          ),
          _QuickAction(
            icon: Icons.class_outlined,
            label: 'Create Class',
            onTap: () {},
          ),
          _QuickAction(
            icon: Icons.calendar_today_outlined,
            label: 'Edit Timetable',
            onTap: () {},
          ),
          _QuickAction(
            icon: Icons.campaign_outlined,
            label: 'Send Announcement',
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_QuickAction> createState() => _QuickActionState();
}

class _QuickActionState extends State<_QuickAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(widget.icon,
                  size: 16,
                  color: _hovered
                      ? AppColors.navy
                      : AppColors.textSecondary),
              const SizedBox(width: 12),
              Text(
                widget.label,
                style: AppTextStyles.bodyMedium.copyWith(
                  color:
                      _hovered ? AppColors.navy : AppColors.textSecondary,
                  fontWeight:
                      _hovered ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
              const Spacer(),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: _hovered
                      ? AppColors.navy
                      : AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
