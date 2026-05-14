import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/class_model.dart';
import '../../providers/class_subject_provider.dart';
import '../../providers/app_providers.dart';
import '../../providers/teacher_provider.dart';
import '../../widgets/common/em_data_table.dart';
import '../../widgets/common/confirm_delete_dialog.dart';

class ClassesScreen extends ConsumerWidget {
  const ClassesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(filteredClassesProvider);
    final allClasses = ref.watch(classesProvider);
    final search = ref.watch(classSearchProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──────────────────────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Classes', style: AppTextStyles.h1),
                  const SizedBox(height: 2),
                  allClasses.when(
                    data: (list) => Text('${list.length} active classes',
                        style: AppTextStyles.bodyMedium),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showClassDialog(context, ref),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Class'),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // ── Search ───────────────────────────────────────────────────────
        _SearchBar(
          value: search,
          onChanged: (v) =>
              ref.read(classSearchProvider.notifier).state = v,
          hint: 'Search by class name or teacher…',
        ),

        const SizedBox(height: 16),

        // ── Table ────────────────────────────────────────────────────────
        filtered.when(
          loading: () => const Center(
              child: Padding(
                  padding: EdgeInsets.all(48),
                  child:
                      CircularProgressIndicator(color: AppColors.navy))),
          error: (e, _) => _ErrorState(message: e.toString()),
          data: (classes) => EMDataTable<ClassModel>(
            emptyMessage: search.isNotEmpty
                ? 'No classes match "$search"'
                : 'No classes yet',
            emptySubtitle: search.isNotEmpty
                ? 'Try a different search term'
                : 'Add your first class to get started',
            emptyIcon: Icons.class_outlined,
            columns: [
              EMColumn(
                label: 'Class',
                builder: (c) => _ClassCell(cls: c),
              ),
              EMColumn(
                label: 'Class Teacher',
                width: 180,
                builder: (c) => c.classTeacherName != null
                    ? Row(children: [
                        const Icon(Icons.person_outline_rounded,
                            size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 6),
                        Text(c.classTeacherName!,
                            style: AppTextStyles.bodyMedium),
                      ])
                    : Text('Unassigned',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textMuted)),
              ),
              EMColumn(
                label: 'Occupancy',
                width: 200,
                builder: (c) => _OccupancyBar(cls: c),
              ),
              EMColumn(
                label: '',
                width: 80,
                builder: (c) => _RowActions(
                  cls: c,
                  onEdit: () => _showClassDialog(context, ref, cls: c),
                ),
              ),
            ],
            rows: classes,
          ),
        ),
      ],
    );
  }

  void _showClassDialog(BuildContext context, WidgetRef ref,
      {ClassModel? cls}) {
    showDialog(
      context: context,
      builder: (_) => _ClassDialog(cls: cls),
    );
  }
}

// ─── Occupancy bar ────────────────────────────────────────────────────────────

class _OccupancyBar extends StatelessWidget {
  final ClassModel cls;
  const _OccupancyBar({required this.cls});

  Color get _color {
    final pct = cls.occupancyPercent;
    if (pct >= 0.9) return AppColors.error;
    if (pct >= 0.7) return AppColors.warning;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '${cls.studentCount}/${cls.capacity}',
          style: AppTextStyles.bodyMedium,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: cls.occupancyPercent,
              minHeight: 6,
              backgroundColor: AppColors.surface,
              valueColor: AlwaysStoppedAnimation<Color>(_color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(cls.occupancyPercent * 100).toStringAsFixed(0)}%',
          style: AppTextStyles.bodySmall,
        ),
      ],
    );
  }
}

// ─── Class cell ───────────────────────────────────────────────────────────────

class _ClassCell extends StatelessWidget {
  final ClassModel cls;
  const _ClassCell({required this.cls});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.amberLight,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            cls.stream,
            style: const TextStyle(
              color: AppColors.amberDark,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(cls.name, style: AppTextStyles.labelLarge),
            Text(cls.grade, style: AppTextStyles.bodySmall),
          ],
        ),
      ],
    );
  }
}

// ─── Row actions ──────────────────────────────────────────────────────────────

class _RowActions extends ConsumerWidget {
  final ClassModel cls;
  final VoidCallback onEdit;
  const _RowActions({required this.cls, required this.onEdit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _ActionIcon(icon: Icons.edit_outlined, tooltip: 'Edit', onTap: onEdit),
        const SizedBox(width: 4),
        _ActionIcon(
          icon: Icons.delete_outline_rounded,
          tooltip: 'Remove',
          color: AppColors.error,
          onTap: () => ConfirmDeleteDialog.show(
            context,
            title: 'Remove class?',
            message:
                '${cls.name} will be removed. Students will need to be reassigned.',
            confirmLabel: 'Remove',
            onConfirm: () =>
                ref.read(classCrudProvider.notifier).deleteClass(cls.id),
          ),
        ),
      ],
    );
  }
}

// ─── Add / Edit dialog ────────────────────────────────────────────────────────

class _ClassDialog extends ConsumerStatefulWidget {
  final ClassModel? cls;
  const _ClassDialog({this.cls});

  @override
  ConsumerState<_ClassDialog> createState() => _ClassDialogState();
}

class _ClassDialogState extends ConsumerState<_ClassDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _gradeCtrl;
  late final TextEditingController _streamCtrl;
  late final TextEditingController _capacityCtrl;
  String? _selectedTeacherId;
  String? _selectedTeacherName;

  bool get _isEditing => widget.cls != null;

  // Grade options for Zambian curriculum
  final List<String> _grades = [
    'Grade 1', 'Grade 2', 'Grade 3', 'Grade 4',
    'Grade 5', 'Grade 6', 'Grade 7', 'Grade 8',
    'Grade 9', 'Grade 10', 'Grade 11', 'Grade 12',
  ];
  String? _selectedGrade;

  @override
  void initState() {
    super.initState();
    final c = widget.cls;
    _selectedGrade = c?.grade;
    _streamCtrl = TextEditingController(text: c?.stream ?? '');
    _capacityCtrl =
        TextEditingController(text: (c?.capacity ?? 40).toString());
    _selectedTeacherId = c?.classTeacherId;
    _selectedTeacherName = c?.classTeacherName;
    _gradeCtrl = TextEditingController(text: c?.grade ?? '');
  }

  @override
  void dispose() {
    _gradeCtrl.dispose();
    _streamCtrl.dispose();
    _capacityCtrl.dispose();
    super.dispose();
  }

  String get _computedName =>
      '${_selectedGrade ?? ''} ${_streamCtrl.text.trim()}'.trim();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final schoolId = ref.read(selectedSchoolIdProvider) ?? '';

    final cls = ClassModel(
      id: widget.cls?.id ?? const Uuid().v4(),
      schoolId: schoolId,
      name: _computedName,
      grade: _selectedGrade!,
      stream: _streamCtrl.text.trim().toUpperCase(),
      classTeacherId: _selectedTeacherId,
      classTeacherName: _selectedTeacherName,
      capacity: int.tryParse(_capacityCtrl.text) ?? 40,
      studentCount: widget.cls?.studentCount ?? 0,
      createdAt: widget.cls?.createdAt ?? DateTime.now(),
    );

    final notifier = ref.read(classCrudProvider.notifier);
    final success = _isEditing
        ? await notifier.updateClass(cls)
        : await notifier.addClass(cls);

    if (success && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final crudState = ref.watch(classCrudProvider);
    final teachersAsync = ref.watch(teachersProvider);

    return Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      backgroundColor: AppColors.white,
      child: SizedBox(
        width: 460,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    const Icon(Icons.class_outlined,
                        size: 20, color: AppColors.navy),
                    const SizedBox(width: 8),
                    Text(_isEditing ? 'Edit Class' : 'Add Class',
                        style: AppTextStyles.h2),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded,
                          size: 18, color: AppColors.textMuted),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                if (crudState.hasError) ...[
                  _ErrorBanner(message: crudState.errorMessage!),
                  const SizedBox(height: 16),
                ],

                // Grade + Stream row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _LabeledField(
                        label: 'Grade',
                        required: true,
                        child: DropdownButtonFormField<String>(
                          value: _selectedGrade,
                          hint: const Text('Select grade'),
                          onChanged: (v) =>
                              setState(() => _selectedGrade = v),
                          validator: (v) =>
                              v == null ? 'Select a grade' : null,
                          items: _grades
                              .map((g) => DropdownMenuItem(
                                  value: g, child: Text(g)))
                              .toList(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _LabeledField(
                        label: 'Stream',
                        required: true,
                        child: TextFormField(
                          controller: _streamCtrl,
                          textCapitalization: TextCapitalization.characters,
                          maxLength: 3,
                          decoration: const InputDecoration(
                            hintText: 'e.g. A',
                            counterText: '',
                          ),
                          onChanged: (_) => setState(() {}),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Required'
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),

                // Preview
                if (_computedName.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.amberLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.visibility_outlined,
                            size: 13, color: AppColors.amberDark),
                        const SizedBox(width: 6),
                        Text(
                          'Will be named: $_computedName',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.amberDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Capacity
                _LabeledField(
                  label: 'Capacity',
                  child: TextFormField(
                    controller: _capacityCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly
                    ],
                    decoration: const InputDecoration(
                        hintText: '40',
                        suffixText: 'students'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final n = int.tryParse(v);
                      if (n == null || n < 1) return 'Enter a valid number';
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Class teacher dropdown
                _LabeledField(
                  label: 'Class Teacher',
                  child: teachersAsync.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (_, __) =>
                        const Text('Could not load teachers'),
                    data: (teachers) => DropdownButtonFormField<String>(
                      value: _selectedTeacherId,
                      hint: const Text('Select teacher (optional)'),
                      onChanged: (id) {
                        setState(() {
                          _selectedTeacherId = id;
                          _selectedTeacherName = id == null
                              ? null
                              : teachers
                                  .firstWhere((t) => t.id == id)
                                  .fullName;
                        });
                      },
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('— None —'),
                        ),
                        ...teachers.map((t) => DropdownMenuItem(
                              value: t.id,
                              child: Text(t.fullName),
                            )),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: crudState.isLoading ? null : _submit,
                        child: crudState.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.white))
                            : Text(_isEditing
                                ? 'Save Changes'
                                : 'Add Class'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Shared helpers ───────────────────────────────────────────────────────────

class _SearchBar extends StatefulWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final String hint;
  const _SearchBar(
      {required this.value,
      required this.onChanged,
      required this.hint});

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: _ctrl,
        onChanged: widget.onChanged,
        style: AppTextStyles.bodyLarge.copyWith(fontSize: 13),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: AppTextStyles.bodySmall.copyWith(fontSize: 13),
          prefixIcon: const Icon(Icons.search_rounded,
              size: 18, color: AppColors.textMuted),
          suffixIcon: _ctrl.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _ctrl.clear();
                    widget.onChanged('');
                  },
                  child: const Icon(Icons.close_rounded,
                      size: 16, color: AppColors.textMuted),
                )
              : null,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  final bool required;
  const _LabeledField(
      {required this.label, required this.child, this.required = false});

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
      padding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(8),
        border:
            Border.all(color: AppColors.error.withOpacity(0.3)),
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

class _ActionIcon extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;
  const _ActionIcon(
      {required this.icon,
      required this.tooltip,
      required this.onTap,
      this.color = AppColors.textSecondary});

  @override
  State<_ActionIcon> createState() => _ActionIconState();
}

class _ActionIconState extends State<_ActionIcon> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: _hovered
                  ? widget.color.withOpacity(0.08)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(widget.icon, size: 16, color: widget.color),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;

  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: AppColors.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Something went wrong',
              style: AppTextStyles.labelLarge,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}