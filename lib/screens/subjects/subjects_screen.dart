import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/subject.dart';
import '../../providers/class_subject_provider.dart';
import '../../providers/app_providers.dart';
import '../../widgets/common/confirm_delete_dialog.dart';

class SubjectsScreen extends ConsumerWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(filteredSubjectsProvider);
    final allSubjects = ref.watch(subjectsProvider);
    final search = ref.watch(subjectSearchProvider);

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
                  Text('Subjects', style: AppTextStyles.h1),
                  const SizedBox(height: 2),
                  allSubjects.when(
                    data: (list) => Text('${list.length} subjects',
                        style: AppTextStyles.bodyMedium),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showSubjectDialog(context, ref),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Subject'),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // ── Search ───────────────────────────────────────────────────────
        _SearchBar(
          value: search,
          onChanged: (v) =>
              ref.read(subjectSearchProvider.notifier).state = v,
        ),

        const SizedBox(height: 20),

        // ── Card grid ────────────────────────────────────────────────────
        filtered.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: CircularProgressIndicator(color: AppColors.navy),
            ),
          ),
          error: (e, _) => _ErrorState(message: e.toString()),
          data: (subjects) => subjects.isEmpty
              ? _EmptyState(
                  message: search.isNotEmpty
                      ? 'No subjects match "$search"'
                      : 'No subjects yet',
                  subtitle: search.isNotEmpty
                      ? 'Try a different search'
                      : 'Add your first subject to get started',
                )
              : LayoutBuilder(builder: (context, constraints) {
                  final cols = constraints.maxWidth > 900
                      ? 4
                      : constraints.maxWidth > 600
                          ? 3
                          : 2;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.8,
                    ),
                    itemCount: subjects.length,
                    itemBuilder: (context, i) => _SubjectCard(
                      subject: subjects[i],
                      onEdit: () => _showSubjectDialog(context, ref,
                          subject: subjects[i]),
                    ),
                  );
                }),
        ),
      ],
    );
  }

  void _showSubjectDialog(BuildContext context, WidgetRef ref,
      {Subject? subject}) {
    showDialog(
      context: context,
      builder: (_) => _SubjectDialog(subject: subject),
    );
  }
}

// ─── Subject card ─────────────────────────────────────────────────────────────

class _SubjectCard extends ConsumerWidget {
  final Subject subject;
  final VoidCallback onEdit;
  const _SubjectCard({required this.subject, required this.onEdit});

  // Generate a consistent colour from the subject name
  Color get _color {
    final palette = [
      AppColors.info,
      AppColors.success,
      AppColors.amber,
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFF0891B2),
      const Color(0xFF059669),
      const Color(0xFFB45309),
    ];
    return palette[subject.name.length % palette.length];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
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
              // Code badge
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  subject.code,
                  style: TextStyle(
                    color: _color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Spacer(),
              // Action menu
              _SubjectActions(
                subject: subject,
                onEdit: onEdit,
              ),
            ],
          ),
          const Spacer(),
          Text(subject.name, style: AppTextStyles.h3),
          if (subject.description != null) ...[
            const SizedBox(height: 2),
            Text(
              subject.description!,
              style: AppTextStyles.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _SubjectActions extends ConsumerWidget {
  final Subject subject;
  final VoidCallback onEdit;
  const _SubjectActions(
      {required this.subject, required this.onEdit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      onSelected: (v) {
        if (v == 'edit') onEdit();
        if (v == 'delete') {
          ConfirmDeleteDialog.show(
            context,
            title: 'Remove subject?',
            message:
                '"${subject.name}" will be removed. It will be unlinked from all teachers and timetable slots.',
            confirmLabel: 'Remove',
            onConfirm: () => ref
                .read(subjectCrudProvider.notifier)
                .deleteSubject(subject.id),
          );
        }
      },
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.border),
      ),
      color: AppColors.white,
      elevation: 4,
      shadowColor: Colors.black12,
      offset: const Offset(0, 32),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'edit',
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(children: [
            const Icon(Icons.edit_outlined,
                size: 15, color: AppColors.textSecondary),
            const SizedBox(width: 10),
            Text('Edit', style: AppTextStyles.bodyMedium),
          ]),
        ),
        PopupMenuItem(
          value: 'delete',
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(children: [
            const Icon(Icons.delete_outline_rounded,
                size: 15, color: AppColors.error),
            const SizedBox(width: 10),
            Text('Remove',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.error)),
          ]),
        ),
      ],
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.border),
        ),
        child: const Icon(Icons.more_horiz_rounded,
            size: 14, color: AppColors.textMuted),
      ),
    );
  }
}

// ─── Add / Edit dialog ────────────────────────────────────────────────────────

class _SubjectDialog extends ConsumerStatefulWidget {
  final Subject? subject;
  const _SubjectDialog({this.subject});

  @override
  ConsumerState<_SubjectDialog> createState() => _SubjectDialogState();
}

class _SubjectDialogState extends ConsumerState<_SubjectDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _codeCtrl;
  late final TextEditingController _descCtrl;

  bool get _isEditing => widget.subject != null;

  @override
  void initState() {
    super.initState();
    final s = widget.subject;
    _nameCtrl = TextEditingController(text: s?.name ?? '');
    _codeCtrl = TextEditingController(text: s?.code ?? '');
    _descCtrl = TextEditingController(text: s?.description ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // Auto-generate code from name (first 4 chars uppercase)
  void _autoCode() {
    if (_codeCtrl.text.isEmpty && _nameCtrl.text.isNotEmpty) {
      final words = _nameCtrl.text.trim().split(' ');
      String code;
      if (words.length >= 2) {
        code = words.map((w) => w.isNotEmpty ? w[0] : '').join().toUpperCase();
      } else {
        code = _nameCtrl.text
            .substring(0, _nameCtrl.text.length.clamp(0, 4))
            .toUpperCase();
      }
      _codeCtrl.text = code;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final schoolId = ref.read(selectedSchoolIdProvider) ?? '';

    final subject = Subject(
      id: widget.subject?.id ?? const Uuid().v4(),
      schoolId: schoolId,
      name: _nameCtrl.text.trim(),
      code: _codeCtrl.text.trim().toUpperCase(),
      description: _descCtrl.text.trim().isEmpty
          ? null
          : _descCtrl.text.trim(),
      createdAt: widget.subject?.createdAt ?? DateTime.now(),
    );

    final notifier = ref.read(subjectCrudProvider.notifier);
    final success = _isEditing
        ? await notifier.updateSubject(subject)
        : await notifier.addSubject(subject);

    if (success && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final crudState = ref.watch(subjectCrudProvider);

    return Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      backgroundColor: AppColors.white,
      child: SizedBox(
        width: 440,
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
                    const Icon(Icons.book_outlined,
                        size: 20, color: AppColors.navy),
                    const SizedBox(width: 8),
                    Text(
                        _isEditing ? 'Edit Subject' : 'Add Subject',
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

                // Name + Code
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _LabeledField(
                        label: 'Subject Name',
                        required: true,
                        child: TextFormField(
                          controller: _nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                              hintText: 'e.g. Mathematics'),
                          onChanged: (_) => setState(() {}),
                          onEditingComplete: _autoCode,
                          validator: (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Name is required'
                                  : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _LabeledField(
                        label: 'Code',
                        required: true,
                        child: TextFormField(
                          controller: _codeCtrl,
                          textCapitalization: TextCapitalization.characters,
                          maxLength: 6,
                          decoration: const InputDecoration(
                            hintText: 'MATH',
                            counterText: '',
                          ),
                          validator: (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Required'
                                  : null,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Description
                _LabeledField(
                  label: 'Description',
                  child: TextFormField(
                    controller: _descCtrl,
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Optional short description',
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
                                : 'Add Subject'),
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
  const _SearchBar({required this.value, required this.onChanged});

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
          hintText: 'Search by name or code…',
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

class _EmptyState extends StatelessWidget {
  final String message;
  final String subtitle;
  const _EmptyState(
      {required this.message, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 56),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.book_outlined,
                  size: 22, color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            Text(message, style: AppTextStyles.h3),
            const SizedBox(height: 4),
            Text(subtitle, style: AppTextStyles.bodyMedium),
          ],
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