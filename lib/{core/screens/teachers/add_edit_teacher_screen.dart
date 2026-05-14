import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/teacher.dart';
import '../../providers/teacher_provider.dart';
import '../../providers/app_providers.dart';

class AddEditTeacherScreen extends ConsumerStatefulWidget {
  final Teacher? teacher;
  const AddEditTeacherScreen({this.teacher, super.key});

  @override
  ConsumerState<AddEditTeacherScreen> createState() =>
      _AddEditTeacherScreenState();
}

class _AddEditTeacherScreenState extends ConsumerState<AddEditTeacherScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _qualCtrl;

  DateTime? _joinedAt;

  // Selected subject IDs
  final Set<String> _selectedSubjectIds = {};
  // Selected class IDs
  final Set<String> _selectedClassIds = {};

  bool get _isEditing => widget.teacher != null;

  // Mock data — replace with Firestore streams
  final List<Map<String, String>> _subjects = const [
    {'id': 'sub_001', 'name': 'Mathematics'},
    {'id': 'sub_002', 'name': 'English'},
    {'id': 'sub_003', 'name': 'Science'},
    {'id': 'sub_004', 'name': 'Biology'},
    {'id': 'sub_005', 'name': 'Chemistry'},
    {'id': 'sub_006', 'name': 'Physics'},
    {'id': 'sub_007', 'name': 'History'},
    {'id': 'sub_008', 'name': 'Geography'},
    {'id': 'sub_009', 'name': 'Civic Education'},
    {'id': 'sub_010', 'name': 'Computer Studies'},
    {'id': 'sub_011', 'name': 'Religious Education'},
    {'id': 'sub_012', 'name': 'Physical Education'},
  ];

  final List<Map<String, String>> _classes = const [
    {'id': 'cls_001', 'name': 'Grade 1A'},
    {'id': 'cls_002', 'name': 'Grade 2A'},
    {'id': 'cls_003', 'name': 'Grade 3A'},
    {'id': 'cls_004', 'name': 'Grade 4A'},
    {'id': 'cls_005', 'name': 'Grade 5A'},
    {'id': 'cls_006', 'name': 'Grade 6A'},
    {'id': 'cls_007', 'name': 'Grade 7A'},
    {'id': 'cls_008', 'name': 'Grade 8A'},
    {'id': 'cls_009', 'name': 'Grade 9A'},
    {'id': 'cls_010', 'name': 'Grade 10A'},
    {'id': 'cls_011', 'name': 'Grade 11A'},
    {'id': 'cls_012', 'name': 'Grade 12A'},
  ];

  @override
  void initState() {
    super.initState();
    final t = widget.teacher;
    _firstNameCtrl = TextEditingController(text: t?.firstName ?? '');
    _lastNameCtrl = TextEditingController(text: t?.lastName ?? '');
    _emailCtrl = TextEditingController(text: t?.email ?? '');
    _phoneCtrl = TextEditingController(text: t?.phone ?? '');
    _qualCtrl = TextEditingController(text: t?.qualification ?? '');
    if (t != null) {
      _joinedAt = t.joinedAt;
      _selectedSubjectIds.addAll(t.subjectIds);
      _selectedClassIds.addAll(t.classIds);
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _qualCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _joinedAt ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme:
              const ColorScheme.light(primary: AppColors.navy),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _joinedAt = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    String phone = _phoneCtrl.text.trim();
    if (phone.startsWith('0')) phone = '26${phone.substring(1)}';
    if (phone.isNotEmpty && !phone.startsWith('260')) phone = '260$phone';

    final subjectNames = _subjects
        .where((s) => _selectedSubjectIds.contains(s['id']))
        .map((s) => s['name']!)
        .toList();

    final classNames = _classes
        .where((c) => _selectedClassIds.contains(c['id']))
        .map((c) => c['name']!)
        .toList();

    final schoolId = ref.read(selectedSchoolIdProvider) ?? '';

    final teacher = Teacher(
      id: widget.teacher?.id ?? const Uuid().v4(),
      schoolId: schoolId,
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: phone,
      subjectIds: _selectedSubjectIds.toList(),
      subjectNames: subjectNames,
      classIds: _selectedClassIds.toList(),
      classNames: classNames,
      qualification: _qualCtrl.text.trim().isEmpty
          ? null
          : _qualCtrl.text.trim(),
      joinedAt: _joinedAt,
    );

    final notifier = ref.read(teacherCrudProvider.notifier);
    final success = _isEditing
        ? await notifier.updateTeacher(teacher)
        : await notifier.addTeacher(teacher);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Teacher updated successfully'
              : 'Teacher added successfully'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final crudState = ref.watch(teacherCrudProvider);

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
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              _isEditing ? 'Edit Teacher' : 'Add Teacher',
              style: AppTextStyles.h1,
            ),
          ],
        ),

        const SizedBox(height: 24),

        if (crudState.hasError) ...[
          _ErrorBanner(message: crudState.errorMessage!),
          const SizedBox(height: 16),
        ],

        LayoutBuilder(builder: (context, constraints) {
          final isWide = constraints.maxWidth > 700;
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Personal info
                _FormCard(
                  title: 'Personal Information',
                  icon: Icons.person_outline_rounded,
                  children: [
                    if (isWide)
                      Row(children: [
                        Expanded(child: _field('First Name', _firstNameCtrl,
                            hint: 'e.g. Mwamba', required: true,
                            caps: TextCapitalization.words)),
                        const SizedBox(width: 16),
                        Expanded(child: _field('Last Name', _lastNameCtrl,
                            hint: 'e.g. Tembo', required: true,
                            caps: TextCapitalization.words)),
                      ])
                    else ...[
                      _field('First Name', _firstNameCtrl,
                          hint: 'e.g. Mwamba', required: true,
                          caps: TextCapitalization.words),
                      const SizedBox(height: 16),
                      _field('Last Name', _lastNameCtrl,
                          hint: 'e.g. Tembo', required: true,
                          caps: TextCapitalization.words),
                    ],
                    const SizedBox(height: 16),
                    _field('Qualification', _qualCtrl,
                        hint: 'e.g. B.Ed Mathematics'),
                  ],
                ),

                const SizedBox(height: 16),

                // Contact info
                _FormCard(
                  title: 'Contact Details',
                  icon: Icons.contact_phone_outlined,
                  children: [
                    if (isWide)
                      Row(children: [
                        Expanded(child: _emailField()),
                        const SizedBox(width: 16),
                        Expanded(child: _phoneField()),
                      ])
                    else ...[
                      _emailField(),
                      const SizedBox(height: 16),
                      _phoneField(),
                    ],
                    const SizedBox(height: 16),
                    _LabeledField(
                      label: 'Date Joined',
                      child: GestureDetector(
                        onTap: _pickDate,
                        child: AbsorbPointer(
                          child: TextFormField(
                            readOnly: true,
                            controller: TextEditingController(
                              text: _joinedAt != null
                                  ? DateFormat('d MMM yyyy').format(_joinedAt!)
                                  : '',
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Select date',
                              suffixIcon: Icon(Icons.calendar_today_outlined, size: 16),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Subject assignment
                _FormCard(
                  title: 'Subjects',
                  icon: Icons.book_outlined,
                  subtitle: 'Select subjects this teacher can teach',
                  children: [
                    _MultiSelectGrid(
                      items: _subjects,
                      selectedIds: _selectedSubjectIds,
                      color: AppColors.info,
                      bgColor: AppColors.infoLight,
                      onToggle: (id) =>
                          setState(() => _selectedSubjectIds.contains(id)
                              ? _selectedSubjectIds.remove(id)
                              : _selectedSubjectIds.add(id)),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Class assignment
                _FormCard(
                  title: 'Class Assignments',
                  icon: Icons.class_outlined,
                  subtitle: 'Select classes this teacher is responsible for',
                  children: [
                    _MultiSelectGrid(
                      items: _classes,
                      selectedIds: _selectedClassIds,
                      color: AppColors.amber,
                      bgColor: AppColors.amberLight,
                      onToggle: (id) =>
                          setState(() => _selectedClassIds.contains(id)
                              ? _selectedClassIds.remove(id)
                              : _selectedClassIds.add(id)),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Actions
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
                            : Text(_isEditing
                                ? 'Save Changes'
                                : 'Add Teacher'),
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

  // ── Field helpers ──────────────────────────────────────────────────────────

  Widget _field(
    String label,
    TextEditingController ctrl, {
    String? hint,
    bool required = false,
    TextCapitalization caps = TextCapitalization.none,
    TextInputType keyboard = TextInputType.text,
  }) =>
      _LabeledField(
        label: label,
        required: required,
        child: TextFormField(
          controller: ctrl,
          keyboardType: keyboard,
          textCapitalization: caps,
          decoration: InputDecoration(hintText: hint),
          validator: required
              ? (v) => v == null || v.trim().isEmpty ? '$label is required' : null
              : null,
        ),
      );

  Widget _emailField() => _LabeledField(
        label: 'Email Address',
        required: true,
        child: TextFormField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration:
              const InputDecoration(hintText: 'teacher@school.com'),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Email is required';
            if (!v.contains('@')) return 'Enter a valid email';
            return null;
          },
        ),
      );

  Widget _phoneField() => _LabeledField(
        label: 'Phone Number',
        child: TextFormField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            hintText: '0971 000 000',
            prefixText: '+260 ',
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return null;
            if (v.replaceAll(RegExp(r'\D'), '').length < 9) {
              return 'Enter a valid Zambian number';
            }
            return null;
          },
        ),
      );
}

// ─── Multi-select grid ────────────────────────────────────────────────────────

class _MultiSelectGrid extends StatelessWidget {
  final List<Map<String, String>> items;
  final Set<String> selectedIds;
  final Color color;
  final Color bgColor;
  final ValueChanged<String> onToggle;

  const _MultiSelectGrid({
    required this.items,
    required this.selectedIds,
    required this.color,
    required this.bgColor,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        final id = item['id']!;
        final name = item['name']!;
        final selected = selectedIds.contains(id);

        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          child: FilterChip(
            label: Text(name),
            selected: selected,
            onSelected: (_) => onToggle(id),
            selectedColor: bgColor,
            checkmarkColor: color,
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight:
                  selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? color : AppColors.textSecondary,
            ),
            backgroundColor: AppColors.surface,
            side: BorderSide(
              color: selected
                  ? color.withOpacity(0.4)
                  : AppColors.border,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Shared form widgets ──────────────────────────────────────────────────────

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
        Row(children: [
          Text(label, style: AppTextStyles.labelLarge),
          if (required)
            const Text(' *',
                style: TextStyle(color: AppColors.error, fontSize: 13)),
        ]),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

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
