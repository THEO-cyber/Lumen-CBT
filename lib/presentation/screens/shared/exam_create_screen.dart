import 'package:flutter/material.dart' hide NavigationMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/core_providers.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/label_helpers.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// FR-EX-05: creates a draft exam. The question set must be chosen in the
/// same step as creation - `CreateExamUseCase` has no "empty draft" state
/// to add questions to afterwards - so this screen doubles as the
/// question picker for the exam's subject.
class ExamCreateScreen extends ConsumerStatefulWidget {
  const ExamCreateScreen({this.allowedSubjectIds, super.key});

  final Set<String>? allowedSubjectIds;

  @override
  ConsumerState<ExamCreateScreen> createState() => _ExamCreateScreenState();
}

class _ExamCreateScreenState extends ConsumerState<ExamCreateScreen> {
  final _titleController = TextEditingController();
  final _durationController = TextEditingController(text: '60');
  final _passMarkController = TextEditingController(text: '50');

  List<Subject> _subjects = [];
  List<SchoolClass> _classes = [];
  String? _subjectId;
  String? _classId;
  List<Question> _bankQuestions = [];
  final Set<String> _selectedQuestionIds = {};

  DateTime _windowOpen = DateTime.now();
  DateTime _windowClose = DateTime.now().add(const Duration(days: 1));
  NavigationMode _navigationMode = NavigationMode.free;
  ReleasePolicy _releasePolicy = ReleasePolicy.immediateWithCorrections;
  bool _shuffleQuestions = true;
  bool _shuffleOptions = true;

  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _passMarkController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    var subjects = await ref.read(academicRepositoryProvider).listSubjects();
    final allowed = widget.allowedSubjectIds;
    if (allowed != null) {
      subjects = subjects.where((s) => allowed.contains(s.id)).toList();
    }
    final classes = await ref.read(academicRepositoryProvider).listClasses();
    _subjectId ??= subjects.firstOrNull?.id;
    _classId ??= classes.firstOrNull?.id;
    await _loadQuestions();
    if (!mounted) return;
    setState(() {
      _subjects = subjects;
      _classes = classes;
      _loading = false;
    });
  }

  Future<void> _loadQuestions() async {
    final subjectId = _subjectId;
    final questions = subjectId == null
        ? <Question>[]
        : await ref.read(questionRepositoryProvider).listBySubject(subjectId);
    if (!mounted) return;
    setState(() {
      _bankQuestions = questions;
      _selectedQuestionIds.removeWhere((id) => !questions.any((q) => q.id == id));
    });
  }

  Future<void> _pickDateTime(bool isOpen) async {
    final initial = isOpen ? _windowOpen : _windowClose;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial));
    if (time == null) return;
    final combined = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      if (isOpen) {
        _windowOpen = combined;
      } else {
        _windowClose = combined;
      }
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (_titleController.text.trim().isEmpty) {
      setState(() => _error = l10n.examCreateTitleRequiredError);
      return;
    }
    if (_subjectId == null || _classId == null) {
      setState(() => _error = l10n.examCreateSubjectClassError);
      return;
    }
    if (_selectedQuestionIds.isEmpty) {
      setState(() => _error = l10n.examCreateNoQuestionSelectedError);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });

    final now = ref.read(clockProvider).now();
    final draft = Exam(
      id: ref.read(idGeneratorProvider).generate(),
      title: _titleController.text.trim(),
      subjectId: _subjectId!,
      classId: _classId!,
      durationMin: int.tryParse(_durationController.text.trim()) ?? 0,
      windowOpen: _windowOpen.toUtc(),
      windowClose: _windowClose.toUtc(),
      passMark: double.tryParse(_passMarkController.text.trim()) ?? 0,
      numberOfQuestions: _selectedQuestionIds.length,
      shuffleQuestions: _shuffleQuestions,
      shuffleOptions: _shuffleOptions,
      navigationMode: _navigationMode,
      releasePolicy: _releasePolicy,
      status: ExamStatus.draft,
      createdAt: now,
      updatedAt: now,
    );
    final result = await ref
        .read(createExamUseCaseProvider)
        .call(draftExam: draft, questionIds: _selectedQuestionIds.toList());
    if (!mounted) return;
    if (result.isErr) {
      setState(() {
        _saving = false;
        _error = result.failureOrNull!.message;
      });
      return;
    }
    Navigator.of(context).pop(result.valueOrNull!.id);
  }

  String _formatDateTime(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.examCreateAppBarTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LumenSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(labelText: l10n.examCreateTitleLabel),
                ),
                const SizedBox(height: LumenSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _subjectId,
                        decoration: InputDecoration(labelText: l10n.examOverviewSubject),
                        items: [
                          for (final s in _subjects) DropdownMenuItem(value: s.id, child: Text(s.name)),
                        ],
                        onChanged: (value) {
                          setState(() => _subjectId = value);
                          _loadQuestions();
                        },
                      ),
                    ),
                    const SizedBox(width: LumenSpacing.sm),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _classId,
                        decoration: InputDecoration(labelText: l10n.examOverviewClass),
                        items: [
                          for (final c in _classes) DropdownMenuItem(value: c.id, child: Text(c.name)),
                        ],
                        onChanged: (value) => setState(() => _classId = value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LumenSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: l10n.examCreateDurationLabel),
                      ),
                    ),
                    const SizedBox(width: LumenSpacing.sm),
                    Expanded(
                      child: TextField(
                        controller: _passMarkController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: l10n.examOverviewPassMark),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LumenSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pickDateTime(true),
                        child: Text(l10n.examCreateOpensLabel(_formatDateTime(_windowOpen))),
                      ),
                    ),
                    const SizedBox(width: LumenSpacing.sm),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pickDateTime(false),
                        child: Text(l10n.examCreateClosesLabel(_formatDateTime(_windowClose))),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LumenSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<NavigationMode>(
                        initialValue: _navigationMode,
                        decoration: InputDecoration(labelText: l10n.examOverviewNavigation),
                        items: [
                          DropdownMenuItem(
                            value: NavigationMode.free,
                            child: Text(l10n.examCreateFreeNavigation),
                          ),
                          DropdownMenuItem(
                            value: NavigationMode.forwardOnly,
                            child: Text(l10n.examCreateForwardOnly),
                          ),
                        ],
                        onChanged: (value) => setState(() => _navigationMode = value ?? _navigationMode),
                      ),
                    ),
                    const SizedBox(width: LumenSpacing.sm),
                    Expanded(
                      child: DropdownButtonFormField<ReleasePolicy>(
                        initialValue: _releasePolicy,
                        decoration: InputDecoration(labelText: l10n.examCreateResultReleaseLabel),
                        items: [
                          for (final policy in ReleasePolicy.values)
                            DropdownMenuItem(value: policy, child: Text(releasePolicyLabel(l10n, policy))),
                        ],
                        onChanged: (value) => setState(() => _releasePolicy = value ?? _releasePolicy),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LumenSpacing.sm),
                CheckboxListTile(
                  value: _shuffleQuestions,
                  title: Text(l10n.examCreateShuffleQuestionsLabel),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (v) => setState(() => _shuffleQuestions = v ?? true),
                ),
                CheckboxListTile(
                  value: _shuffleOptions,
                  title: Text(l10n.examCreateShuffleOptionsLabel),
                  subtitle: Text(l10n.examCreateShuffleOptionsHint),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (v) => setState(() => _shuffleOptions = v ?? true),
                ),
                const SizedBox(height: LumenSpacing.lg),
                Text(
                  l10n.examCreateQuestionsHeading(_selectedQuestionIds.length),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: LumenSpacing.xs),
                if (_bankQuestions.isEmpty)
                  Text(l10n.examCreateNoQuestions)
                else
                  Card(
                    child: Column(
                      children: [
                        for (final q in _bankQuestions)
                          CheckboxListTile(
                            value: _selectedQuestionIds.contains(q.id),
                            title: Text(q.stem, maxLines: 2, overflow: TextOverflow.ellipsis),
                            subtitle: Text(l10n.examCreateQuestionSubtitle(
                              questionTypeLabel(l10n, q.type),
                              q.marks.toString(),
                            )),
                            onChanged: (checked) => setState(() {
                              if (checked ?? false) {
                                _selectedQuestionIds.add(q.id);
                              } else {
                                _selectedQuestionIds.remove(q.id);
                              }
                            }),
                          ),
                      ],
                    ),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: LumenSpacing.md),
                  Text(_error!, style: const TextStyle(color: LumenColors.danger)),
                ],
                const SizedBox(height: LumenSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: _saving ? null : () => Navigator.of(context).pop(),
                      child: Text(l10n.commonCancel),
                    ),
                    const SizedBox(width: LumenSpacing.sm),
                    ElevatedButton(
                      onPressed: _saving ? null : _submit,
                      child: _saving
                          ? const SizedBox(
                              height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(l10n.examCreateSubmitButton),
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
