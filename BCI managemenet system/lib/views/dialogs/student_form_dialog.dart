import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/student.dart';
import '../../providers/bci_provider.dart';
import '../../theme/app_theme.dart';
import '../widgets/dialog_components.dart';

class StudentFormDialog extends StatefulWidget {
  final Student? studentToEdit;

  const StudentFormDialog({super.key, this.studentToEdit});

  @override
  State<StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends State<StudentFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _notesController;

  String _department = 'Computer Science';
  String _status = 'Active';
  String _colorHex = '4F46E5';

  final List<String> _departments = [
    'Computer Science',
    'Software Engineering',
    'Data Science',
    'Information Technology',
    'Cyber Security',
    'Artificial Intelligence'
  ];

  final List<String> _statusOptions = ['Active', 'On Leave', 'Graduated'];

  final List<String> _colorOptions = [
    '4F46E5', // Indigo
    '06B6D4', // Cyan
    '10B981', // Emerald
    'F59E0B', // Amber
    'EC4899', // Pink
    '8B5CF6', // Purple
  ];

  @override
  void initState() {
    super.initState();
    final s = widget.studentToEdit;
    _nameController = TextEditingController(text: s?.name ?? '');
    _emailController = TextEditingController(text: s?.email ?? '');
    _phoneController = TextEditingController(text: s?.phone ?? '');
    _notesController = TextEditingController(text: s?.notes ?? '');

    if (s != null) {
      if (_departments.contains(s.department)) {
        _department = s.department;
      } else {
        _department = _departments.first;
      }
      _status = s.status;
      _colorHex = s.avatarColorHex;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<BciProvider>(context, listen: false);
    final isEditing = widget.studentToEdit != null;

    final student = Student(
      id: isEditing
          ? widget.studentToEdit!.id
          : 'STU-${(1000 + provider.students.length + 1)}',
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      department: _department,
      status: _status,
      enrolledDate: isEditing ? widget.studentToEdit!.enrolledDate : DateTime.now(),
      avatarColorHex: _colorHex,
      notes: _notesController.text.trim(),
    );

    if (isEditing) {
      provider.updateStudent(student);
    } else {
      provider.addStudent(student);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.studentToEdit != null;
    final provider = Provider.of<BciProvider>(context, listen: false);

    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (DRY Widget)
                DialogHeader(
                  icon: isEditing ? Icons.edit_rounded : Icons.person_add_rounded,
                  title: isEditing ? 'Edit Student Record' : 'Add New Student',
                  accentColor: AppColors.primary,
                ),

                // Name
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (val) => provider.studentValidator.validateName(val),
                ),
                const SizedBox(height: 14),

                // Email & Phone Row
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address *',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (val) => provider.studentValidator.validateEmail(val),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number *',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (val) => provider.studentValidator.validatePhone(val),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Department Dropdown
                DropdownButtonFormField<String>(
                  value: _department,
                  decoration: const InputDecoration(
                    labelText: 'Department',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                  items: _departments.map((dept) {
                    return DropdownMenuItem(
                      value: dept,
                      child: Text(dept),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _department = val);
                  },
                ),
                const SizedBox(height: 14),

                // Status Option
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Academic Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _status,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            items: _statusOptions.map((st) {
                              return DropdownMenuItem(value: st, child: Text(st));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _status = val);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Avatar Color Selection (DRY Widget)
                const Text('Avatar Color Theme', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ColorPickerRow(
                  colorOptions: _colorOptions,
                  selectedColorHex: _colorHex,
                  onSelectColor: (hex) => setState(() => _colorHex = hex),
                ),
                const SizedBox(height: 16),

                // Notes
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes / Remarks',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 24),

                // Action Buttons (DRY Widget)
                DialogActionButtons(
                  submitLabel: isEditing ? 'Save Changes' : 'Create Student',
                  submitColor: AppColors.primary,
                  onSubmit: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
