import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.toString();

    return Container(
      width: AppConstants.sidebarWidth,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.navy,
        border: Border(
          right: BorderSide(color: AppColors.navyLight),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo / Brand
          _SidebarLogo(),

          const SizedBox(height: 8),

          // Main nav
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('MAIN MENU', style: AppTextStyles.sidebarSection),
          ),

          const SizedBox(height: 6),

          // Nav items — main group
          ...sidebarItems
              .where((item) => _isMainGroup(item.route))
              .map((item) => _SidebarNavItem(
                    item: item,
                    isActive: _isActive(currentRoute, item.route),
                  )),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('REPORTS', style: AppTextStyles.sidebarSection),
          ),

          const SizedBox(height: 6),

          // Nav items — reports group
          ...sidebarItems
              .where((item) => _isReportsGroup(item.route))
              .map((item) => _SidebarNavItem(
                    item: item,
                    isActive: _isActive(currentRoute, item.route),
                  )),

          const Spacer(),

          // Bottom divider + settings
          Container(
            height: 1,
            color: AppColors.navyLight,
            margin: const EdgeInsets.symmetric(horizontal: 12),
          ),

          const SizedBox(height: 8),

          _SidebarNavItem(
            item: const SidebarItem(
              label: 'Settings',
              icon: Icons.settings_outlined,
              iconFilled: Icons.settings_rounded,
              route: '/settings',
            ),
            isActive: currentRoute.startsWith('/settings'),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  bool _isActive(String currentRoute, String itemRoute) {
    if (itemRoute == '/dashboard') return currentRoute == '/dashboard';
    return currentRoute.startsWith(itemRoute);
  }

  bool _isMainGroup(String route) => const [
        '/dashboard',
        '/students',
        '/teachers',
        '/classes',
        '/subjects',
        '/timetable',
      ].contains(route);

  bool _isReportsGroup(String route) => const [
        '/attendance',
        '/announcements',
      ].contains(route);
}

// ─── Logo ────────────────────────────────────────────────────────────────────

class _SidebarLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppConstants.topBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.navyLight),
        ),
      ),
      child: Row(
        children: [
          // Logo mark
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.amber,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: const Text(
              'E',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'EdMaster',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Admin Portal',
                style: TextStyle(
                  color: AppColors.textOnDarkMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Nav Item ────────────────────────────────────────────────────────────────

class _SidebarNavItem extends StatefulWidget {
  final SidebarItem item;
  final bool isActive;

  const _SidebarNavItem({
    required this.item,
    required this.isActive,
  });

  @override
  State<_SidebarNavItem> createState() => _SidebarNavItemState();
}

class _SidebarNavItemState extends State<_SidebarNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bool highlighted = widget.isActive || _hovered;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1.5),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: () => context.go(widget.item.route),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: widget.isActive
                  ? AppColors.navyLight
                  : _hovered
                      ? AppColors.navyLight.withOpacity(0.5)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                // Active indicator bar
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 3,
                  height: widget.isActive ? 18 : 0,
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(width: widget.isActive ? 8 : 11),
                // Icon
                Icon(
                  widget.isActive ? widget.item.iconFilled : widget.item.icon,
                  size: 18,
                  color: widget.isActive
                      ? AppColors.white
                      : highlighted
                          ? AppColors.white.withOpacity(0.8)
                          : AppColors.textOnDarkMuted,
                ),
                const SizedBox(width: 10),
                // Label
                Text(
                  widget.item.label,
                  style: widget.isActive
                      ? AppTextStyles.sidebarItemActive
                      : AppTextStyles.sidebarItem.copyWith(
                          color: highlighted
                              ? AppColors.white.withOpacity(0.8)
                              : null,
                        ),
                ),
                // Active amber dot
                if (widget.isActive) ...[
                  const Spacer(),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.amber,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
