import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import 'sidebar.dart';
import 'top_bar.dart';

class MainLayout extends StatelessWidget {
  final Widget child;

  const MainLayout({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Row(
        children: [
          // Fixed sidebar
          const Sidebar(),

          // Main content area
          Expanded(
            child: Column(
              children: [
                // Top bar
                const TopBar(),

                // Page content
                Expanded(
                  child: _ContentArea(child: child),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContentArea extends StatelessWidget {
  final Widget child;

  const _ContentArea({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      thumbVisibility: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.contentPadding),
        child: child,
      ),
    );
  }
}
