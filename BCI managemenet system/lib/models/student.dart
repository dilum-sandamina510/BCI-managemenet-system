import 'dart:convert';

class Student {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String department;
  final String status; // Active, Graduated, On Leave
  final DateTime enrolledDate;
  final String avatarColorHex;
  final String notes;

  Student({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.department,
    this.status = 'Active',
    required this.enrolledDate,
    this.avatarColorHex = '4F46E5',
    this.notes = '',
  });

  Student copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? department,
    String? status,
    DateTime? enrolledDate,
    String? avatarColorHex,
    String? notes,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      status: status ?? this.status,
      enrolledDate: enrolledDate ?? this.enrolledDate,
      avatarColorHex: avatarColorHex ?? this.avatarColorHex,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'department': department,
      'status': status,
      'enrolledDate': enrolledDate.toIso8601String(),
      'avatarColorHex': avatarColorHex,
      'notes': notes,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      department: map['department'] ?? 'Computer Science',
      status: map['status'] ?? 'Active',
      enrolledDate: map['enrolledDate'] != null
          ? DateTime.parse(map['enrolledDate'])
          : DateTime.now(),
      avatarColorHex: map['avatarColorHex'] ?? '4F46E5',
      notes: map['notes'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory Student.fromJson(String source) => Student.fromMap(json.decode(source));
}
