import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bci_provider.dart';
import '../theme/app_theme.dart';
import 'dashboard/dashboard_view.dart';
import 'students/student_list_view.dart';
import 'courses/course_list_view.dart';
import 'enrolments/enrolment_hub_view.dart';
import 'solid/fee_calculator_view.dart';
import 'solid/notification_view.dart';
import 'solid/role_capabilities_view.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BciProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Widget> views = const [
      DashboardView(),
      StudentListView(),
      CourseListView(),
      EnrolmentHubView(),
      FeeCalculatorView(),
      NotificationView(),
      RoleCapabilitiesView(),
    ];

    final titles = [
      'Dashboard Overview',
      'Student Records Management',
      'Course Catalog & Schedules',
      'Student Course Enrolment Hub',
      'OCP: Fee Discount Calculator',
      'LSP: Student Notification Sender',
      'ISP: Role Capability Demonstrator',
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.school_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BCI Management System',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  titles[provider.currentTab],
                  style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.normal),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Counter badge
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.stars_rounded, size: 16, color: AppColors.primaryLight),
                const SizedBox(width: 6),
                Text(
                  '${provider.students.length} Students | ${provider.courses.length} Courses',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryLight),
                ),
              ],
            ),
          ),
          // Theme Toggle Switch
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark ? Colors.amber : AppColors.primary,
            ),
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            onPressed: () => provider.toggleTheme(),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 900;

          if (isWide) {
            // Desktop & Tablet Navigation Rail Layout
            return Row(
              children: [
                NavigationRail(
                  selectedIndex: provider.currentTab,
                  onDestinationSelected: (index) => provider.setTab(index),
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  selectedIconTheme: const IconThemeData(color: AppColors.primary, size: 24),
                  selectedLabelTextStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                    fontSize: 11,
                  ),
                  unselectedLabelTextStyle: const TextStyle(color: Colors.grey, fontSize: 11),
                  leading: const SizedBox(height: 10),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard_rounded),
                      label: Text('Dashboard'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.people_outline_rounded),
                      selectedIcon: Icon(Icons.people_rounded),
                      label: Text('Students'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book_rounded),
                      label: Text('Courses'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.how_to_reg_outlined),
                      selectedIcon: Icon(Icons.how_to_reg_rounded),
                      label: Text('Enrolment'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.calculate_outlined),
                      selectedIcon: Icon(Icons.calculate_rounded),
                      label: Text('OCP: Fee'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.mark_email_read_outlined),
                      selectedIcon: Icon(Icons.mark_email_read_rounded),
                      label: Text('LSP: Notify'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.admin_panel_settings_outlined),
                      selectedIcon: Icon(Icons.admin_panel_settings_rounded),
                      label: Text('ISP: Roles'),
                    ),
                  ],
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: views[provider.currentTab],
                  ),
                ),
              ],
            );
          } else {
            // Mobile Bottom Navigation Bar Layout
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: views[provider.currentTab],
            );
          }
        },
      ),
      bottomNavigationBar: MediaQuery.of(context).size.width <= 900
          ? NavigationBar(
              selectedIndex: provider.currentTab,
              onDestinationSelected: (index) => provider.setTab(index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline_rounded),
                  selectedIcon: Icon(Icons.people_rounded),
                  label: 'Students',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'Courses',
                ),
                NavigationDestination(
                  icon: Icon(Icons.how_to_reg_outlined),
                  selectedIcon: Icon(Icons.how_to_reg_rounded),
                  label: 'Enrolment',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calculate_outlined),
                  selectedIcon: Icon(Icons.calculate_rounded),
                  label: 'OCP: Fee',
                ),
                NavigationDestination(
                  icon: Icon(Icons.mark_email_read_outlined),
                  selectedIcon: Icon(Icons.mark_email_read_rounded),
                  label: 'LSP: Notify',
                ),
                NavigationDestination(
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  selectedIcon: Icon(Icons.admin_panel_settings_rounded),
                  label: 'ISP: Roles',
                ),
              ],
            )
          : null,
    );
  }
}
