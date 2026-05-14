import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const double sidebarWidth     = 240;
  static const double sidebarCollapsed = 64;
  static const double topBarHeight     = 64;
  static const double contentPadding  = 24;
  static const double cardRadius      = 12;
  static const double borderRadius    = 8;
}

class SidebarItem {
  final String label;
  final IconData icon;
  final IconData iconFilled;
  final String route;

  const SidebarItem({
    required this.label,
    required this.icon,
    required this.iconFilled,
    required this.route,
  });
}

const List<SidebarItem> sidebarItems = [
  SidebarItem(
    label: 'Dashboard',
    icon: Icons.grid_view_outlined,
    iconFilled: Icons.grid_view_rounded,
    route: '/dashboard',
  ),
  SidebarItem(
    label: 'Students',
    icon: Icons.people_outline_rounded,
    iconFilled: Icons.people_rounded,
    route: '/students',
  ),
  SidebarItem(
    label: 'Teachers',
    icon: Icons.school_outlined,
    iconFilled: Icons.school_rounded,
    route: '/teachers',
  ),
  SidebarItem(
    label: 'Classes',
    icon: Icons.class_outlined,
    iconFilled: Icons.class_rounded,
    route: '/classes',
  ),
  SidebarItem(
    label: 'Subjects',
    icon: Icons.book_outlined,
    iconFilled: Icons.book_rounded,
    route: '/subjects',
  ),
  SidebarItem(
    label: 'Timetable',
    icon: Icons.calendar_today_outlined,
    iconFilled: Icons.calendar_today_rounded,
    route: '/timetable',
  ),
  SidebarItem(
    label: 'Attendance',
    icon: Icons.fact_check_outlined,
    iconFilled: Icons.fact_check_rounded,
    route: '/attendance',
  ),
  SidebarItem(
    label: 'Announcements',
    icon: Icons.campaign_outlined,
    iconFilled: Icons.campaign_rounded,
    route: '/announcements',
  ),
];
