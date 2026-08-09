library;

/// Segregated capability interfaces for Interface Segregation Principle (ISP) Demonstration
/// Clients should not be forced to depend on methods they do not use.

abstract class StudentRecordViewer {
  String viewStudents();
}

abstract class StudentRecordEditor {
  String addOrEditStudent();
}

abstract class CourseRecordViewer {
  String viewCourses();
}

abstract class CourseRecordEditor {
  String addOrEditCourse();
}

abstract class AttendanceViewer {
  String viewAttendance();
}

abstract class AttendanceMarker {
  String markAttendance();
}

abstract class AttendanceExporter {
  String exportAttendance();
}
