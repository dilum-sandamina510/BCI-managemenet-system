import '../core/interfaces/role_capabilities.dart';

class ParentRole implements StudentRecordViewer, AttendanceViewer {
  @override
  String viewStudents() => 'Parent: Viewed child academic profile & progress summary.';

  @override
  String viewAttendance() => 'Parent: Viewed child attendance history.';
}
