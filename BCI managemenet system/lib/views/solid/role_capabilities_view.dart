import 'package:flutter/material.dart';
import '../../core/interfaces/role_capabilities.dart';
import '../../roles/student_role.dart';
import '../../roles/lecturer_role.dart';
import '../../roles/administrator_role.dart';
import '../../roles/parent_role.dart';
import '../../theme/app_theme.dart';

class RoleOptionItem {
  final String name;
  final Object user;
  final String description;

  const RoleOptionItem({
    required this.name,
    required this.user,
    required this.description,
  });
}

class RoleCapabilitiesView extends StatefulWidget {
  const RoleCapabilitiesView({super.key});

  @override
  State<RoleCapabilitiesView> createState() => _RoleCapabilitiesViewState();
}

class _RoleCapabilitiesViewState extends State<RoleCapabilitiesView> {
  final List<RoleOptionItem> _roles = [
    RoleOptionItem(
      name: 'Student Role',
      user: StudentRole(),
      description: 'Permitted only to view personal academic & attendance records.',
    ),
    RoleOptionItem(
      name: 'Lecturer Role',
      user: LecturerRole(),
      description: 'Permitted to view module rosters and mark session attendance.',
    ),
    RoleOptionItem(
      name: 'Administrator Role',
      user: AdministratorRole(),
      description: 'Full authorization to view, edit, mark, and export reports.',
    ),
    RoleOptionItem(
      name: 'Parent Role',
      user: ParentRole(),
      description: 'Permitted to view child progress and attendance summaries.',
    ),
  ];

  late RoleOptionItem _selectedRole = _roles.first;
  String _activityOutput = 'Select an authorized action below to test capability.';

  void _run(String Function() action) {
    setState(() {
      _activityOutput = action();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = _selectedRole.user;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // Header Banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.warning, AppColors.danger],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.warning.withValues(alpha: 0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Interface Segregation Principle (ISP) Demo',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        Text(
                          'Role-Based Capability Demonstrator',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Core Idea: Roles implement only the small, focused interfaces they actually need (e.g. StudentRecordViewer, AttendanceMarker, AttendanceExporter). The UI uses Dart runtime type checking (`is`) to render buttons ONLY for authorized capabilities.',
                style: TextStyle(color: Colors.white, fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Role Selector Dropdown Card
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Active System Role',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<RoleOptionItem>(
                  value: _selectedRole,
                  decoration: InputDecoration(
                    labelText: 'System Access Role',
                    prefixIcon: const Icon(Icons.badge_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: _roles
                      .map(
                        (role) => DropdownMenuItem(
                          value: role,
                          child: Text(role.name),
                        ),
                      )
                      .toList(),
                  onChanged: (role) {
                    if (role != null) {
                      setState(() {
                        _selectedRole = role;
                        _activityOutput = 'Select an authorized action below to test capability.';
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.security, size: 18, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedRole.description,
                          style: const TextStyle(fontSize: 12, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'Authorized Actions (Dynamically Rendered by ISP Interfaces)',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        // 1. Student Record Viewer Capability Card
        if (user is StudentRecordViewer)
          _buildCapabilityCard(
            title: 'View Student Records',
            subtitle: 'StudentRecordViewer Interface',
            icon: Icons.people_outline,
            color: AppColors.primary,
            onPressed: () => _run(user.viewStudents),
          ),

        // 2. Student Record Editor Capability Card
        if (user is StudentRecordEditor)
          _buildCapabilityCard(
            title: 'Add / Edit Student Records',
            subtitle: 'StudentRecordEditor Interface',
            icon: Icons.person_add_outlined,
            color: AppColors.secondary,
            onPressed: () => _run(user.addOrEditStudent),
          ),

        // 3. Course Record Viewer Capability Card
        if (user is CourseRecordViewer)
          _buildCapabilityCard(
            title: 'View Course Catalog & Schedules',
            subtitle: 'CourseRecordViewer Interface',
            icon: Icons.menu_book_outlined,
            color: AppColors.info,
            onPressed: () => _run(user.viewCourses),
          ),

        // 4. Course Record Editor Capability Card
        if (user is CourseRecordEditor)
          _buildCapabilityCard(
            title: 'Add / Edit Course Catalog',
            subtitle: 'CourseRecordEditor Interface',
            icon: Icons.edit_note_outlined,
            color: AppColors.warning,
            onPressed: () => _run(user.addOrEditCourse),
          ),

        // 5. Attendance Viewer Capability Card
        if (user is AttendanceViewer)
          _buildCapabilityCard(
            title: 'View Attendance Records',
            subtitle: 'AttendanceViewer Interface',
            icon: Icons.visibility_outlined,
            color: AppColors.accent,
            onPressed: () => _run(user.viewAttendance),
          ),

        // 6. Attendance Marker Capability Card
        if (user is AttendanceMarker)
          _buildCapabilityCard(
            title: 'Mark Session Attendance',
            subtitle: 'AttendanceMarker Interface',
            icon: Icons.fact_check_outlined,
            color: Colors.purple,
            onPressed: () => _run(user.markAttendance),
          ),

        // 7. Attendance Exporter Capability Card
        if (user is AttendanceExporter)
          _buildCapabilityCard(
            title: 'Export Attendance Reports (CSV)',
            subtitle: 'AttendanceExporter Interface',
            icon: Icons.file_download_outlined,
            color: Colors.deepOrange,
            onPressed: () => _run(user.exportAttendance),
          ),

        const SizedBox(height: 24),

        // Action Output Logs Card
        Card(
          elevation: 2,
          color: AppColors.darkSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.terminal_rounded, color: AppColors.accent, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Capability Output Log',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                const Divider(color: Colors.white24, height: 20),
                Text(
                  _activityOutput,
                  style: const TextStyle(color: Colors.lightGreenAccent, fontFamily: 'monospace', fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCapabilityCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          subtitle: Text(subtitle, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
          trailing: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Execute Action'),
          ),
        ),
      ),
    );
  }
}
