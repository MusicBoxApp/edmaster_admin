import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'models/teacher.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/students/students_screen.dart';
import 'screens/students/add_edit_student_screen.dart';
import 'screens/students/student_detail_screen.dart';
import 'screens/teachers/teachers_screen.dart';
import 'screens/teachers/add_edit_teacher_screen.dart';
import 'screens/teachers/teacher_detail_screen.dart';
import 'widgets/layout/main_layout.dart';
import 'models/student.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  const PlaceholderScreen({required this.title, this.icon = Icons.construction_outlined, super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, size: 26, color: const Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF0F1F3D))),
          const SizedBox(height: 4),
          const Text('This module is coming soon', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}

const bool skipLogin = true;

GoRouter buildRouter(WidgetRef ref) {
  return GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) {
      if (skipLogin) return null; // 👈 THIS SKIPS EVERYTHING

      final isLoggedIn = ref.read(authProvider).isLoggedIn;
      final isOnLogin = state.uri.path == '/login';

      if (!isLoggedIn && !isOnLogin) return '/login';
      if (isLoggedIn && isOnLogin) return '/dashboard';

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) => MainLayout(child: child),
        routes: [
          GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),

          // ── Students ────────────────────────────────────────────────────
          GoRoute(path: '/students', builder: (_, __) => const StudentsScreen()),
          GoRoute(path: '/students/add', builder: (_, __) => const AddEditStudentScreen()),
          GoRoute(path: '/students/:id', builder: (_, s) => StudentDetailScreen(studentId: s.pathParameters['id']!)),
          GoRoute(
            path: '/students/:id/edit',
            builder: (_, state) => AddEditStudentScreen(student: state.extra as Student?),
          ),

          // ── Teachers ────────────────────────────────────────────────────
          GoRoute(path: '/teachers', builder: (_, __) => const TeachersScreen()),
          GoRoute(path: '/teachers/add', builder: (_, __) => const AddEditTeacherScreen()),
          GoRoute(path: '/teachers/:id', builder: (_, s) => TeacherDetailScreen(teacherId: s.pathParameters['id']!)),
          GoRoute(
            path: '/teachers/:id/edit',
            builder: (_, state) => AddEditTeacherScreen(teacher: state.extra as Teacher?),
          ),

          // ── Placeholders ────────────────────────────────────────────────
          GoRoute(path: '/classes',       builder: (_, __) => const PlaceholderScreen(title: 'Classes',       icon: Icons.class_rounded)),
          GoRoute(path: '/subjects',      builder: (_, __) => const PlaceholderScreen(title: 'Subjects',      icon: Icons.book_rounded)),
          GoRoute(path: '/timetable',     builder: (_, __) => const PlaceholderScreen(title: 'Timetable',     icon: Icons.calendar_today_rounded)),
          GoRoute(path: '/attendance',    builder: (_, __) => const PlaceholderScreen(title: 'Attendance',    icon: Icons.fact_check_rounded)),
          GoRoute(path: '/announcements', builder: (_, __) => const PlaceholderScreen(title: 'Announcements', icon: Icons.campaign_rounded)),
          GoRoute(path: '/settings',      builder: (_, __) => const PlaceholderScreen(title: 'Settings',      icon: Icons.settings_rounded)),
        ],
      ),
    ],
  );
}
