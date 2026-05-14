import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/student.dart';
import '../../providers/student_provider.dart';
import '../../providers/app_providers.dart';

class AddEditStudentScreen extends ConsumerStatefulWidget {
  final Student? student; // null = add mode

  const AddEditStudentScreen({this.student, super.key});

  @override
  ConsumerState<AddEditStudentScreen> createState() =>
      _AddEditStudentScreenState();
}

class _AddEditStudentScreenState extends ConsumerState<AddEditStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _parentNameCtrl;
  late final TextEditingController _parentPhoneCtrl;
  late final TextEditingController _addressCtrl;

  Gender _gender = Gender.male;
  DateTime? _dateOfBirth;
  String? _selectedClassId;
  String? _selectedClassName;

  bool get _isEditing => widget.student != null;

  // Mock classes — replace with Firestore stream
  final List<Map<String, String>> _classes = const [
    {'id': 'cls_001', 'name': 'Grade 1A'},
    {'id': 'cls_002', 'name': 'Grade 1B'},
    {'id': 'cls_003', 'name': 'Grade 2A'},
    {'id': 'cls_004', 'name': 'Grade 2B'},
    {'id': 'cls_005', 'name': 'Grade 3A'},
    {'id': 'cls_006', 'name': 'Grade 4A'},
    {'id': 'cls_007', 'name': 'Grade 5A'},
    {'id': 'cls_008', 'name': 'Grade 6A'},
    {'id': 'cls_009', 'name': 'Grade 7A'},
    {'id': 'cls_010', 'name': 'Grade 8A'},
    {'id': 'cls_011', 'name': 'Grade 9A'},
    {'id': 'cls_012', 'name': 'Grade 12A'},
  ];

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _firstNameCtrl = TextEditingController(text: s?.firstName ?? '');
    _lastNameCtrl = TextEditingController(text: s?.lastName ?? '');
    _parentNameCtrl = TextEditingController(text: s?.parentName ?? '');
    _parentPhoneCtrl = TextEditingController(text: s?.parentPhone ?? '');
    _addressCtrl = TextEditingController(text: s?.address ?? '');
    if (s != null) {
      _gender = s.gender;
      _dateOfBirth = s.dateOfBirth;
      _selectedClassId = s.classId;
      _selectedClassName = s.className;
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _parentNameCtrl.dispose();
    _parentPhoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(DateTime.now().year - 10),
      firstDate: DateTime(DateTime.now().year - 25),
      lastDate: DateTime(DateTime.now().year - 3),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.navy),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a date of birth')),
      );
      return;
    }
    if (_selectedClassId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a class')),
      );
      return;
    }

    final schoolId = ref.read(selectedSchoolIdProvider) ?? '';

    // Normalise phone: 0971... → 260971...
    String? phone = _parentPhoneCtrl.text.trim();
    if (phone.isNotEmpty) {
      if (phone.startsWith('0')) phone = '26${phone.substring(1)}';
      if (!phone.startsWith('260')) phone = '260$phone';
    } else {
      phone = null;
    }

    final student = Student(
      id: widget.student?.id ?? const Uuid().v4(),
      schoolId: schoolId,
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      classId: _selectedClassId!,
      className: _selectedClassName!,
      gender: _gender,
      dateOfBirth: _dateOfBirth!,
      parentPhone: phone,
      parentName: _parentNameCtrl.text.trim().isEmpty
          ? null
          : _parentNameCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty
          ? null
          : _addressCtrl.text.trim(),
      enrolledAt: widget.student?.enrolledAt ?? DateTime.now(),
    );

    final notifier = ref.read(studentCrudProvider.notifier);
    final success = _isEditing
        ? await notifier.updateStudent(student)
        : await notifier.addStudent(student);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Student updated successfully'
              : 'Student added successfully'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final crudState = ref.watch(studentCrudProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──────────────────────────────────────────────────────────
        Row(
          children: [
            IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              _isEditing ? 'Edit Student' : 'Add Student',
              style: AppTextStyles.h1,
            ),
          ],
        ),

        const SizedBox(height: 24),

        // ── Error banner ─────────────────────────────────────────────────
        if (crudState.hasError) ...[
          _ErrorBanner(message: crudState.errorMessage!),
          const SizedBox(height: 16),
        ],

        // ── Form ─────────────────────────────────────────────────────────
        LayoutBuilder(builder: (context, constraints) {
          final isWide = constraints.maxWidth > 700;
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Personal info card
                _FormCard(
                  title: 'Personal Information',
                  icon: Icons.person_outline_rounded,
                  children: [
                    if (isWide)
                      Row(children: [
                        Expanded(child: _firstNameField()),
                        const SizedBox(width: 16),
                        Expanded(child: _lastNameField()),
                      ])
                    else ...[
                      _firstNameField(),
                      const SizedBox(height: 16),
                      _lastNameField(),
                    ],
                    const SizedBox(height: 16),
                    if (isWide)
                      Row(children: [
                        Expanded(child: _genderField()),
                        const SizedBox(width: 16),
                        Expanded(child: _dobField()),
                      ])
                    else ...[
                      _genderField(),
                      const SizedBox(height: 16),
                      _dobField(),
                    ],
                  ],
                ),

                const SizedBox(height: 16),

                // Academic info card
                _FormCard(
                  title: 'Academic Details',
                  icon: Icons.school_outlined,
                  children: [
                    _classDropdown(),
                  ],
                ),

                const SizedBox(height: 16),

                // Parent/guardian card
                _FormCard(
                  title: 'Parent / Guardian',
                  icon: Icons.family_restroom_outlined,
                  subtitle: 'WhatsApp notifications will be sent to this number',
                  children: [
                    if (isWide)
                      Row(children: [
                        Expanded(child: _parentNameField()),
                        const SizedBox(width: 16),
                        Expanded(child: _parentPhoneField()),
                      ])
                    else ...[
                      _parentNameField(),
                      const SizedBox(height: 16),
                      _parentPhoneField(),
                    ],
                    const SizedBox(height: 16),
                    _addressField(),
                  ],
                ),

                const SizedBox(height: 24),

                // Submit
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 160,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: crudState.isLoading ? null : _submit,
                        child: crudState.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : Text(_isEditing ? 'Save Changes' : 'Add Student'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ── Field builders ─────────────────────────────────────────────────────────

  Widget _firstNameField() => _LabeledField(
        label: 'First Name',
        required: true,
        child: TextFormField(
          controller: _firstNameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g. Mwape'),
          validator: (v) =>
              v == null || v.trim().isEmpty ? 'First name is required' : null,
        ),
      );

  Widget _lastNameField() => _LabeledField(
        label: 'Last Name',
        required: true,
        child: TextFormField(
          controller: _lastNameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g. Banda'),
          validator: (v) =>
              v == null || v.trim().isEmpty ? 'Last name is required' : null,
        ),
      );

  Widget _genderField() => _LabeledField(
        label: 'Gender',
        required: true,
        child: DropdownButtonFormField<Gender>(
          value: _gender,
          decoration: const InputDecoration(),
          onChanged: (v) => setState(() => _gender = v!),
          items: const [
            DropdownMenuItem(value: Gender.male, child: Text('Male')),
            DropdownMenuItem(value: Gender.female, child: Text('Female')),
            DropdownMenuItem(value: Gender.other, child: Text('Other')),
          ],
        ),
      );

    Widget _dobField() => _LabeledField(
          label: 'Date of Birth',
          required: true,
          child: GestureDetector(
            onTap: _pickDate,
            child: AbsorbPointer(
              child: TextFormField(
                readOnly: true,
                controller: TextEditingController(
                  text: _dateOfBirth != null
                      ? DateFormat('d MMM yyyy').format(_dateOfBirth!)
                      : '',
                ),
                decoration: const InputDecoration(
                  hintText: 'Select date',
                  suffixIcon: Icon(Icons.calendar_today_outlined, size: 16),
                ),
              ),
            ),
          ),
        );

  Widget _classDropdown() => _LabeledField(
        label: 'Class',
        required: true,
        child: DropdownButtonFormField<String>(
          value: _selectedClassId,
          decoration: const InputDecoration(hintText: 'Select a class'),
          onChanged: (v) {
            setState(() {
              _selectedClassId = v;
              _selectedClassName =
                  _classes.firstWhere((c) => c['id'] == v)['name'];
            });
          },
          validator: (v) => v == null ? 'Please select a class' : null,
          items: _classes
              .map((c) => DropdownMenuItem(
                    value: c['id'],
                    child: Text(c['name']!),
                  ))
              .toList(),
        ),
      );

  Widget _parentNameField() => _LabeledField(
        label: 'Parent / Guardian Name',
        child: TextFormField(
          controller: _parentNameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration:
              const InputDecoration(hintText: 'e.g. Grace Banda'),
        ),
      );

  Widget _parentPhoneField() => _LabeledField(
        label: 'WhatsApp Number',
        child: TextFormField(
          controller: _parentPhoneCtrl,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            hintText: '0971 000 000',
            prefixText: '+260 ',
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return null; // optional
            final digits = v.replaceAll(RegExp(r'\D'), '');
            if (digits.length < 9) return 'Enter a valid Zambian number';
            return null;
          },
        ),
      );

  Widget _addressField() => _LabeledField(
        label: 'Home Address',
        child: TextFormField(
          controller: _addressCtrl,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 2,
          decoration:
              const InputDecoration(hintText: 'e.g. Plot 12, Kabulonga, Lusaka'),
        ),
      );
}

// ─── Form Card ───────────────────────────────────────────────────────────────

class _FormCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? subtitle;
  final List<Widget> children;

  const _FormCard({
    required this.title,
    required this.icon,
    required this.children,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.navy),
              const SizedBox(width: 8),
              Text(title, style: AppTextStyles.h3),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: AppTextStyles.bodySmall),
          ],
          const SizedBox(height: 16),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

// ─── Labeled Field ────────────────────────────────────────────────────────────

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  final bool required;

  const _LabeledField({
    required this.label,
    required this.child,
    this.required = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: AppTextStyles.labelLarge),
            if (required)
              const Text(' *',
                  style: TextStyle(color: AppColors.error, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

// ─── Error Banner ─────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 16, color: AppColors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
