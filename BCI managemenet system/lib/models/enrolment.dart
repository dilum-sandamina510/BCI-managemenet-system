import 'dart:convert';

class Enrolment {
  final String id;
  final String studentId;
  final String courseId;
  final DateTime enrolledDate;
  final String status; // Active, Completed, Dropped

  Enrolment({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.enrolledDate,
    this.status = 'Active',
  });

  Enrolment copyWith({
    String? id,
    String? studentId,
    String? courseId,
    DateTime? enrolledDate,
    String? status,
  }) {
    return Enrolment(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      courseId: courseId ?? this.courseId,
      enrolledDate: enrolledDate ?? this.enrolledDate,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'courseId': courseId,
      'enrolledDate': enrolledDate.toIso8601String(),
      'status': status,
    };
  }

  factory Enrolment.fromMap(Map<String, dynamic> map) {
    return Enrolment(
      id: map['id'] ?? '',
      studentId: map['studentId'] ?? '',
      courseId: map['courseId'] ?? '',
      enrolledDate: map['enrolledDate'] != null
          ? DateTime.parse(map['enrolledDate'])
          : DateTime.now(),
      status: map['status'] ?? 'Active',
    );
  }

  String toJson() => json.encode(toMap());

  factory Enrolment.fromJson(String source) => Enrolment.fromMap(json.decode(source));
}
