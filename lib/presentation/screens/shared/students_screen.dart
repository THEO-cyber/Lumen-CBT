import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import 'package:lumen/application/students/generate_student_logins_use_case.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/csv_import_field.dart';
import 'package:lumen/presentation/screens/shared/empty_state.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// FR-AUTH-03/04: bulk-generates student logins for a class (typed or
/// pasted as CSV), lists students by class, and regenerates exam
/// numbers on demand - one student at a time (a lost-slip replacement)
/// or the whole class at once (a fresh round ahead of a new sitting).
/// Shared between SuperAdmin and Teacher - both manage students the
/// same way, with no separate per-class teacher assignment to scope by.
class StudentsScreen extends ConsumerStatefulWidget {
  const StudentsScreen({super.key});

  @override
  ConsumerState<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends ConsumerState<StudentsScreen> {
  List<SchoolClass> _classes = [];
  String? _selectedClassId;
  List<StudentAccount> _students = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final classes = await ref.read(academicRepositoryProvider).listClasses();
    _selectedClassId ??= classes.firstOrNull?.id;
    final students = _selectedClassId == null
        ? <StudentAccount>[]
        : await ref.read(studentRepositoryProvider).listByClass(_selectedClassId!);
    if (!mounted) return;
    setState(() {
      _classes = classes;
      _students = students;
      _loading = false;
    });
  }

  String get _currentClassName =>
      _classes.firstWhere((c) => c.id == _selectedClassId, orElse: () => _classes.first).name;

  Future<void> _openAddStudents() async {
    final l10n = AppLocalizations.of(context)!;
    final classId = _selectedClassId;
    if (classId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.studentsScreenCreateClassFirst)),
      );
      return;
    }
    final generated = await showDialog<List<GeneratedStudentLogin>>(
      context: context,
      builder: (context) => _AddStudentsDialog(classId: classId),
    );
    if (generated != null && generated.isNotEmpty && mounted) {
      await _reload();
      final className = _classes.firstWhere((c) => c.id == classId).name;
      await _showGeneratedLogins(generated.map((g) => g.account).toList(), className);
    }
  }

  Future<void> _generateCodesForClass() async {
    final l10n = AppLocalizations.of(context)!;
    if (_students.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.studentsScreenGenerateClassCodesTitle),
        content: Text(l10n.studentsScreenGenerateClassCodesContent(_students.length)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.studentsScreenRegenerateButton),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final result = await ref
        .read(regenerateExamLoginCodesUseCaseProvider)
        .call(studentIds: _students.map((s) => s.user.id).toList());
    if (!mounted) return;
    if (result.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      return;
    }
    await _reload();
    if (!mounted) return;
    await _showGeneratedLogins(result.valueOrNull!.map((r) => r.account).toList(), _currentClassName);
  }

  Future<void> _printLoginSlips(List<StudentAccount> accounts, String className) async {
    final bytes = await ref.read(buildLoginSlipsPdfUseCaseProvider).call(
          students: accounts,
          className: className,
        );
    await Printing.layoutPdf(onLayout: (format) async => bytes);
  }

  Future<void> _showGeneratedLogins(List<StudentAccount> accounts, String className) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.studentsScreenLoginsCreatedTitle(accounts.length)),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.studentsScreenWriteDownWarning,
                style: const TextStyle(color: LumenColors.warning, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: LumenSpacing.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: SingleChildScrollView(
                  child: DataTable(
                    columns: [
                      DataColumn(label: Text(l10n.studentsScreenColumnName)),
                      DataColumn(label: Text(l10n.studentsScreenColumnExamNumber)),
                    ],
                    rows: [
                      for (final a in accounts)
                        DataRow(cells: [
                          DataCell(Text(a.user.fullName)),
                          DataCell(Text(a.profile.examNumber)),
                        ]),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () => _printLoginSlips(accounts, className),
            icon: const Icon(Icons.print_outlined),
            label: Text(l10n.studentsScreenPrintSlipsButton),
          ),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.studentsScreenDoneButton)),
        ],
      ),
    );
  }

  Future<void> _regenerateCode(StudentAccount account) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.studentsScreenRegenerateCodeTitle),
        content: Text(l10n.studentsScreenRegenerateCodeContent(account.user.fullName)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.studentsScreenRegenerateButton),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final result = await ref
        .read(regenerateExamLoginCodesUseCaseProvider)
        .call(studentIds: [account.user.id]);
    if (!mounted) return;
    if (result.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      return;
    }
    await _reload();
    if (!mounted) return;
    final updated = result.valueOrNull!.single.account;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.studentsScreenNewCodeTitle(account.user.fullName)),
        content: SelectableText(
          updated.profile.examNumber,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () => _printLoginSlips([updated], _currentClassName),
            icon: const Icon(Icons.print_outlined),
            label: Text(l10n.studentsScreenPrintSlipsButton),
          ),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.studentsScreenDoneButton)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(LumenSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A Wrap, not a Row: a class dropdown plus two labelled buttons
          // is too wide for a narrow window, and WrapAlignment.spaceBetween
          // keeps today's side-by-side look whenever it still fits while
          // letting the buttons drop to their own line when it doesn't,
          // instead of overflowing off the edge of the screen.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: LumenSpacing.sm,
            runSpacing: LumenSpacing.sm,
            children: [
              DropdownButton<String>(
                value: _selectedClassId,
                hint: Text(l10n.studentsScreenChooseClassHint),
                items: [
                  for (final c in _classes) DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (value) {
                  setState(() => _selectedClassId = value);
                  _reload();
                },
              ),
              Wrap(
                spacing: LumenSpacing.sm,
                runSpacing: LumenSpacing.sm,
                children: [
                  if (_students.isNotEmpty)
                    OutlinedButton.icon(
                      onPressed: _generateCodesForClass,
                      icon: const Icon(Icons.qr_code_2_outlined),
                      label: Text(l10n.studentsScreenGenerateClassCodesButton),
                    ),
                  ElevatedButton.icon(
                    onPressed: _openAddStudents,
                    icon: const Icon(Icons.person_add),
                    label: Text(l10n.studentsScreenAddStudentsButton),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: LumenSpacing.md),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _students.isEmpty
                    ? EmptyState(icon: Icons.groups_outlined, message: l10n.studentsScreenNoStudents)
                    : ListView.separated(
                        itemCount: _students.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, index) {
                          final account = _students[index];
                          return ListTile(
                            title: Text(account.user.fullName),
                            subtitle: Text(account.profile.examNumber),
                            trailing: OutlinedButton(
                              onPressed: () => _regenerateCode(account),
                              child: Text(l10n.studentsScreenRegenerateButton),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

enum _AddMode { typed, csv }

class _AddStudentsDialog extends ConsumerStatefulWidget {
  const _AddStudentsDialog({required this.classId});

  final String classId;

  @override
  ConsumerState<_AddStudentsDialog> createState() => _AddStudentsDialogState();
}

class _AddStudentsDialogState extends ConsumerState<_AddStudentsDialog> {
  _AddMode _mode = _AddMode.typed;
  final _namesController = TextEditingController();
  final _csvController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _namesController.dispose();
    _csvController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _submitting = true;
      _error = null;
    });

    final rows = <StudentRowInput>[];
    if (_mode == _AddMode.typed) {
      for (final line in _namesController.text.split('\n')) {
        final name = line.trim();
        if (name.isEmpty) continue;
        rows.add(StudentRowInput(fullName: name, classId: widget.classId));
      }
      if (rows.isEmpty) {
        setState(() {
          _submitting = false;
          _error = l10n.studentsDialogTypeOneNameError;
        });
        return;
      }
    } else {
      final parsed = await ref.read(parseStudentCsvUseCaseProvider).call(csvContent: _csvController.text);
      if (parsed.isErr) {
        setState(() {
          _submitting = false;
          _error = parsed.failureOrNull!.message;
        });
        return;
      }
      rows.addAll(parsed.valueOrNull!);
    }

    final result = await ref.read(generateStudentLoginsUseCaseProvider).call(rows: rows);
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
      title: Text(l10n.studentsDialogTitle),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<_AddMode>(
              segments: [
                ButtonSegment(value: _AddMode.typed, label: Text(l10n.studentsDialogTypeNamesTab)),
                ButtonSegment(value: _AddMode.csv, label: Text(l10n.studentsDialogPasteCsvTab)),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            const SizedBox(height: LumenSpacing.sm),
            if (_mode == _AddMode.typed)
              TextField(
                controller: _namesController,
                maxLines: 8,
                decoration: InputDecoration(
                  labelText: l10n.studentsDialogOneNamePerLine,
                  alignLabelWithHint: true,
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.studentsDialogCsvHeaderHint,
                    style: const TextStyle(color: LumenColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: LumenSpacing.xs),
                  CsvImportField(
                    controller: _csvController,
                    labelText: l10n.questionBankCsvContentLabel,
                  ),
                ],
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
              : Text(l10n.studentsDialogGenerateButton),
        ),
      ],
    );
  }
}
