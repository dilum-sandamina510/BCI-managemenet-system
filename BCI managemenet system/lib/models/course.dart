import 'dart:convert';

class Course {
  final String id;
  final String code;
  final String title;
  final String department;
  final String instructor;
  final int credits;
  final int maxCapacity;
  final String description;
  final String colorHex;
  final String schedule;

  Course({
    required this.id,
    required this.code,
    required this.title,
    required this.department,
    required this.instructor,
    this.credits = 3,
    this.maxCapacity = 30,
    this.description = '',
    this.colorHex = '06B6D4',
    this.schedule = 'Mon / Wed 10:00 AM',
  });

  Course copyWith({
    String? id,
    String? code,
    String? title,
    String? department,
    String? instructor,
    int? credits,
    int? maxCapacity,
    String? description,
    String? colorHex,
    String? schedule,
  }) {
    return Course(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      department: department ?? this.department,
      instructor: instructor ?? this.instructor,
      credits: credits ?? this.credits,
      maxCapacity: maxCapacity ?? this.maxCapacity,
      description: description ?? this.description,
      colorHex: colorHex ?? this.colorHex,
      schedule: schedule ?? this.schedule,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code,
      'title': title,
      'department': department,
      'instructor': instructor,
      'credits': credits,
      'maxCapacity': maxCapacity,
      'description': description,
      'colorHex': colorHex,
      'schedule': schedule,
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] ?? '',
      code: map['code'] ?? '',
      title: map['title'] ?? '',
      department: map['department'] ?? 'Computer Science',
      instructor: map['instructor'] ?? '',
      credits: map['credits']?.toInt() ?? 3,
      maxCapacity: map['maxCapacity']?.toInt() ?? 30,
      description: map['description'] ?? '',
      colorHex: map['colorHex'] ?? '06B6D4',
      schedule: map['schedule'] ?? 'Mon / Wed 10:00 AM',
    );
  }

  String toJson() => json.encode(toMap());

  factory Course.fromJson(String source) => Course.fromMap(json.decode(source));
}
