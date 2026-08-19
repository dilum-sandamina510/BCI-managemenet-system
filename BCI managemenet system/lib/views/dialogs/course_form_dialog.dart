import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course.dart';
import '../../providers/bci_provider.dart';
import '../../theme/app_theme.dart';
import '../widgets/dialog_components.dart';

class CourseFormDialog extends StatefulWidget {
  final Course? courseToEdit;

  const CourseFormDialog({super.key, this.courseToEdit});

  @override
  State<CourseFormDialog> createState() => _CourseFormDialogState();
}

class _CourseFormDialogState extends State<CourseFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _codeController;
  late TextEditingController _titleController;
  late TextEditingController _instructorController;
  late TextEditingController _creditsController;
  late TextEditingController _capacityController;
  late TextEditingController _scheduleController;
  late TextEditingController _descriptionController;

  String _department = 'Computer Science';
  String _colorHex = '06B6D4';

  final List<String> _departments = [
    'Computer Science',
    'Software Engineering',
    'Data Science',
    'Information Technology',
    'Cyber Security',
    'Artificial Intelligence'
  ];

  final List<String> _colorOptions = [
    '06B6D4', // Cyan
    '4F46E5', // Indigo
    '10B981', // Emerald
    'F59E0B', // Amber
    'EC4899', // Pink
    '8B5CF6', // Purple
  ];

  @override
  void initState() {
    super.initState();
    final c = widget.courseToEdit;
    _codeController = TextEditingController(text: c?.code ?? '');
    _titleController = TextEditingController(text: c?.title ?? '');
    _instructorController = TextEditingController(text: c?.instructor ?? '');
    _creditsController = TextEditingController(text: c != null ? c.credits.toString() : '3');
    _capacityController = TextEditingController(text: c != null ? c.maxCapacity.toString() : '30');
    _scheduleController = TextEditingController(text: c?.schedule ?? 'Mon / Wed 10:00 AM');
    _descriptionController = TextEditingController(text: c?.description ?? '');

    if (c != null) {
      if (_departments.contains(c.department)) {
        _department = c.department;
      } else {
        _department = _departments.first;
      }
      _colorHex = c.colorHex;
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _titleController.dispose();
    _instructorController.dispose();
    _creditsController.dispose();
    _capacityController.dispose();
    _scheduleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<BciProvider>(context, listen: false);
    final isEditing = widget.courseToEdit != null;

    final course = Course(
      id: isEditing ? widget.courseToEdit!.id : 'CRS-${(100 + provider.courses.length + 1)}',
      code: _codeController.text.trim().toUpperCase(),
      title: _titleController.text.trim(),
      department: _department,
      instructor: _instructorController.text.trim(),
      credits: int.tryParse(_creditsController.text) ?? 3,
      maxCapacity: int.tryParse(_capacityController.text) ?? 30,
      schedule: _scheduleController.text.trim(),
      description: _descriptionController.text.trim(),
      colorHex: _colorHex,
    );

    if (isEditing) {
      provider.updateCourse(course);
    } else {
      provider.addCourse(course);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.courseToEdit != null;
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
                  icon: isEditing ? Icons.edit_note_rounded : Icons.menu_book_rounded,
                  title: isEditing ? 'Edit Course Record' : 'Create New Course',
                  accentColor: AppColors.secondary,
                ),

                // Code & Department Row
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _codeController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Course Code *',
                          hintText: 'e.g. CS-301',
                          prefixIcon: Icon(Icons.qr_code_rounded),
                        ),
                        validator: (v) => provider.courseValidator.validateCode(v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        value: _department,
                        decoration: const InputDecoration(
                          labelText: 'Department',
                        ),
                        items: _departments.map((dept) {
                          return DropdownMenuItem(value: dept, child: Text(dept, overflow: TextOverflow.ellipsis));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _department = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Course Title *',
                    hintText: 'e.g. Advanced Machine Learning',
                    prefixIcon: Icon(Icons.menu_book_outlined),
                  ),
                  validator: (v) => provider.courseValidator.validateTitle(v),
                ),
                const SizedBox(height: 14),

                // Instructor
                TextFormField(
                  controller: _instructorController,
                  decoration: const InputDecoration(
                    labelText: 'Instructor Name *',
                    hintText: 'e.g. Dr. Robert Thorne',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (v) => provider.courseValidator.validateInstructor(v),
                ),
                const SizedBox(height: 14),

                // Credits & Capacity Row
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _creditsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Credits *',
                          prefixIcon: Icon(Icons.grade_outlined),
                        ),
                        validator: (v) => provider.courseValidator.validateCredits(v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _capacityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Max Capacity *',
                          prefixIcon: Icon(Icons.people_outline),
                        ),
                        validator: (v) => provider.courseValidator.validateCapacity(v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Schedule
                TextFormField(
                  controller: _scheduleController,
                  decoration: const InputDecoration(
                    labelText: 'Schedule Time',
                    hintText: 'e.g. Mon / Wed 10:00 AM',
                    prefixIcon: Icon(Icons.access_time_rounded),
                  ),
                ),
                const SizedBox(height: 14),

                // Description
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Course Description',
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                ),
                const SizedBox(height: 16),

                // Color Theme Selection (DRY Widget)
                const Text('Card Accent Color', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ColorPickerRow(
                  colorOptions: _colorOptions,
                  selectedColorHex: _colorHex,
                  onSelectColor: (hex) => setState(() => _colorHex = hex),
                ),
                const SizedBox(height: 24),

                // Action Buttons (DRY Widget)
                DialogActionButtons(
                  submitLabel: isEditing ? 'Save Changes' : 'Create Course',
                  submitColor: AppColors.secondary,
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
