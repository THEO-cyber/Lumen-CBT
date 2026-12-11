import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/application/academic/create_teacher_use_case.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/core_providers.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/empty_state.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// FR-SA-03: SuperAdmin-only. Creates teacher accounts and grants each
/// teacher permission over specific subject/class combinations.
class TeachersScreen extends ConsumerStatefulWidget {
  const TeachersScreen({super.key});

  @override
  ConsumerState<TeachersScreen> createState() => _TeachersScreenState();
}

class _TeachersScreenState extends ConsumerState<TeachersScreen> {
  List<UserAccount> _teachers = [];
  List<Subject> _subjects = [];
  List<SchoolClass> _classes = [];
  Map<String, List<TeacherSubject>> _linksByTeacher = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final teachers = await ref.read(userRepositoryProvider).listByRole(UserRole.teacher);
    final subjects = await ref.read(academicRepositoryProvider).listSubjects();
    final classes = await ref.read(academicRepositoryProvider).listClasses();
    final links = <String, List<TeacherSubject>>{};
    for (final teacher in teachers) {
      links[teacher.id] = await ref.read(academicRepositoryProvider).listTeacherSubjects(teacher.id);
    }
    if (!mounted) return;
    setState(() {
      _teachers = teachers;
      _subjects = subjects;
      _classes = classes;
      _linksByTeacher = links;
      _loading = false;
    });
  }

  Future<void> _addTeacher() async {
    final l10n = AppLocalizations.of(context)!;
    final generated = await showDialog<GeneratedTeacherLogin>(
      context: context,
      builder: (context) => const _AddTeacherDialog(),
    );
    if (generated == null || !mounted) return;
    await _reload();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.teachersScreenAccountCreatedTitle(generated.account.fullName)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.teachersScreenWriteDownWarning,
              style: const TextStyle(color: LumenColors.warning, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: LumenSpacing.sm),
            Text(l10n.teachersScreenUsernameLine(generated.account.username)),
            const SizedBox(height: LumenSpacing.xs),
            SelectableText(
              generated.plainPassword,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.studentsScreenDoneButton)),
        ],
      ),
    );
  }

  Future<void> _assignSubject(UserAccount teacher) async {
    final link = await showDialog<TeacherSubject>(
      context: context,
      builder: (context) => _AssignSubjectDialog(
        teacherId: teacher.id,
        subjects: _subjects,
        classes: _classes,
        idGenerator: ref.read(idGeneratorProvider),
      ),
    );
    if (link == null) return;
    final result = await ref.read(assignTeacherSubjectUseCaseProvider).call(link: link);
    if (!mounted) return;
    if (result.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      return;
    }
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(LumenSpacing.lg, LumenSpacing.md, LumenSpacing.lg, 0),
          child: Row(
            children: [
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _addTeacher,
                icon: const Icon(Icons.person_add),
                label: Text(l10n.teachersScreenAddTeacherButton),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _teachers.isEmpty
                  ? EmptyState(icon: Icons.person_outline, message: l10n.teachersScreenNoTeachers)
                  : ListView.separated(
                      padding: const EdgeInsets.all(LumenSpacing.lg),
                      itemCount: _teachers.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (context, index) {
                        final teacher = _teachers[index];
                        final links = _linksByTeacher[teacher.id] ?? const [];
                        final subjectNames = links
                            .map((l) => _subjects.firstWhere((s) => s.id == l.subjectId, orElse: () => Subject(
                                  id: l.subjectId,
                                  name: l.subjectId,
                                  code: '',
                                  createdAt: DateTime.now(),
                                )).name)
                            .toSet()
                            .join(', ');
                        return ListTile(
                          title: Text(teacher.fullName),
                          subtitle: Text(
                            links.isEmpty
                                ? l10n.teachersScreenNoSubjectsSubtitle(teacher.username)
                                : l10n.teachersScreenSubjectsSubtitle(teacher.username, subjectNames),
                          ),
                          trailing: OutlinedButton(
                            onPressed: () => _assignSubject(teacher),
                            child: Text(l10n.teachersScreenAssignSubjectButton),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

class _AddTeacherDialog extends ConsumerStatefulWidget {
  const _AddTeacherDialog();

  @override
  ConsumerState<_AddTeacherDialog> createState() => _AddTeacherDialogState();
}

class _AddTeacherDialogState extends ConsumerState<_AddTeacherDialog> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    final result = await ref.read(createTeacherUseCaseProvider).call(
          fullName: _nameController.text,
          username: _usernameController.text,
        );
    if (!mounted) return;
    if (result.isErr) {
      setState(() {
        _submitting = false;
        _error = result.failureOrNull!.message;
      });
      return;
    }
    Navigator.of(context).pop(result.valueOrNull);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.teachersScreenAddTeacherButton),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.setupFullNameLabel),
            ),
            const SizedBox(height: LumenSpacing.sm),
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(labelText: l10n.setupUsernameLabel),
            ),
            if (_error != null) ...[
              const SizedBox(height: LumenSpacing.sm),
              Text(_error!, style: const TextStyle(color: LumenColors.danger)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l10n.teachersScreenCreateButton),
        ),
      ],
    );
  }
}

class _AssignSubjectDialog extends StatefulWidget {
  const _AssignSubjectDialog({
    required this.teacherId,
    required this.subjects,
    required this.classes,
    required this.idGenerator,
  });

  final String teacherId;
  final List<Subject> subjects;
  final List<SchoolClass> classes;
  final IdGenerator idGenerator;

  @override
  State<_AssignSubjectDialog> createState() => _AssignSubjectDialogState();
}

class _AssignSubjectDialogState extends State<_AssignSubjectDialog> {
  String? _subjectId;
  String? _classId;

  @override
  void initState() {
    super.initState();
    _subjectId = widget.subjects.firstOrNull?.id;
    _classId = widget.classes.firstOrNull?.id;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.teachersScreenAssignSubjectButton),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _subjectId,
            decoration: InputDecoration(labelText: l10n.examOverviewSubject),
            items: [for (final s in widget.subjects) DropdownMenuItem(value: s.id, child: Text(s.name))],
            onChanged: (value) => setState(() => _subjectId = value),
          ),
          const SizedBox(height: LumenSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _classId,
            decoration: InputDecoration(labelText: l10n.examOverviewClass),
            items: [for (final c in widget.classes) DropdownMenuItem(value: c.id, child: Text(c.name))],
            onChanged: (value) => setState(() => _classId = value),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(
          onPressed: _subjectId == null || _classId == null
              ? null
              : () => Navigator.of(context).pop(TeacherSubject(
                    id: widget.idGenerator.generate(),
                    teacherId: widget.teacherId,
                    subjectId: _subjectId!,
                    classId: _classId!,
                  )),
          child: Text(l10n.examDetailAssignButton),
        ),
      ],
    );
  }
}
