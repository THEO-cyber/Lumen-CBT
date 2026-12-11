import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/core/failures.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/csv_import_field.dart';
import 'package:lumen/presentation/screens/shared/empty_state.dart';
import 'package:lumen/presentation/screens/shared/label_helpers.dart';
import 'package:lumen/presentation/screens/shared/question_editor_screen.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// FR-EX-01/02: browse and author the question bank for one subject at a
/// time. When [allowedSubjectIds] is given (a teacher's own subjects via
/// `subjectIdsForTeacher`), the subject picker is scoped to it; a
/// SuperAdmin passes null and sees every subject.
class QuestionBankScreen extends ConsumerStatefulWidget {
  const QuestionBankScreen({this.allowedSubjectIds, super.key});

  final Set<String>? allowedSubjectIds;

  @override
  ConsumerState<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends ConsumerState<QuestionBankScreen> {
  List<Subject> _subjects = [];
  String? _selectedSubjectId;
  List<Question> _questions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    var subjects = await ref.read(academicRepositoryProvider).listSubjects();
    final allowed = widget.allowedSubjectIds;
    if (allowed != null) {
      subjects = subjects.where((s) => allowed.contains(s.id)).toList();
    }
    _selectedSubjectId ??= subjects.firstOrNull?.id;
    final questions = _selectedSubjectId == null
        ? <Question>[]
        : await ref.read(questionRepositoryProvider).listBySubject(_selectedSubjectId!);
    if (!mounted) return;
    setState(() {
      _subjects = subjects;
      _questions = questions;
      _loading = false;
    });
  }

  Future<void> _openEditor({Question? existing}) async {
    final subjectId = _selectedSubjectId;
    if (subjectId == null) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => QuestionEditorScreen(subjectId: subjectId, existing: existing),
      ),
    );
    if (saved == true) await _reload();
  }

  Future<void> _openBulkImport() async {
    final subjectId = _selectedSubjectId;
    if (subjectId == null) return;
    final imported = await showDialog<int>(
      context: context,
      builder: (context) => _BulkImportDialog(subjectId: subjectId),
    );
    if (imported != null && imported > 0 && mounted) {
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.questionBankImportedSnackbar(imported))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(LumenSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A Wrap, not a Row: see students_screen.dart's identical header
          // for why - a subject dropdown plus two labelled buttons can
          // need more width than a narrow window has.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: LumenSpacing.sm,
            runSpacing: LumenSpacing.sm,
            children: [
              if (_subjects.isEmpty)
                Text(l10n.questionBankNoSubjects)
              else
                DropdownButton<String>(
                  value: _selectedSubjectId,
                  items: [
                    for (final s in _subjects) DropdownMenuItem(value: s.id, child: Text(s.name)),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedSubjectId = value);
                    _reload();
                  },
                ),
              Wrap(
                spacing: LumenSpacing.sm,
                runSpacing: LumenSpacing.sm,
                children: [
                  OutlinedButton.icon(
                    onPressed: _selectedSubjectId == null ? null : _openBulkImport,
                    icon: const Icon(Icons.upload_file_outlined),
                    label: Text(l10n.questionBankBulkImportButton),
                  ),
                  ElevatedButton.icon(
                    onPressed: _selectedSubjectId == null ? null : () => _openEditor(),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.questionBankNewQuestionButton),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: LumenSpacing.md),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _questions.isEmpty
                    ? EmptyState(icon: Icons.quiz_outlined, message: l10n.questionBankNoQuestions)
                    : ListView.separated(
                        itemCount: _questions.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, index) {
                          final q = _questions[index];
                          return ListTile(
                            title: Text(q.stem, maxLines: 2, overflow: TextOverflow.ellipsis),
                            subtitle: Text(l10n.questionBankItemSubtitle(
                              questionTypeLabel(l10n, q.type),
                              difficultyLabel(l10n, q.difficulty),
                              q.marks.toString(),
                            )),
                            onTap: () => _openEditor(existing: q),
                            trailing: const Icon(Icons.edit_outlined, size: 18),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

/// FR-EX-01: bulk-adds questions of any type from a pasted CSV, as an
/// alternative to authoring them one at a time in [QuestionEditorScreen].
class _BulkImportDialog extends ConsumerStatefulWidget {
  const _BulkImportDialog({required this.subjectId});

  final String subjectId;

  @override
  ConsumerState<_BulkImportDialog> createState() => _BulkImportDialogState();
}

class _BulkImportDialogState extends ConsumerState<_BulkImportDialog> {
  static const _template = 'type,stem,marks,difficulty,topic,explanation,'
      'optionA,optionA_correct,optionB,optionB_correct,optionC,optionC_correct,optionD,optionD_correct,optionE,optionE_correct,'
      'correctAnswer,fillInAnswers,numericValue,numericTolerance,matchingPairs,rubric';

  final _csvController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _csvController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    final result = await ref
        .read(importQuestionsCsvUseCaseProvider)
        .call(subjectId: widget.subjectId, csvContent: _csvController.text);
    if (!mounted) return;
    if (result.isErr) {
      final failure = result.failureOrNull!;
      final fieldErrors = failure is ValidationFailure ? failure.fieldErrors : const <String, String>{};
      final details = fieldErrors.isEmpty
          ? ''
          : '\n${fieldErrors.entries.map((e) => '${e.key}: ${e.value}').join('\n')}';
      setState(() {
        _submitting = false;
        _error = '${failure.message}$details';
      });
      return;
    }
    Navigator.of(context).pop(result.valueOrNull!.length);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.questionBankImportDialogTitle),
      content: SizedBox(
        width: 640,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.questionBankImportDialogHint,
              style: const TextStyle(color: LumenColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: LumenSpacing.xs),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    _template,
                    style: TextStyle(fontSize: 11, fontFamily: 'monospace', color: LumenColors.textSecondary),
                  ),
                ),
                IconButton(
                  tooltip: l10n.questionBankCopyHeaderTooltip,
                  icon: const Icon(Icons.copy, size: 16),
                  onPressed: () => Clipboard.setData(const ClipboardData(text: _template)),
                ),
              ],
            ),
            const SizedBox(height: LumenSpacing.sm),
            CsvImportField(
              controller: _csvController,
              labelText: l10n.questionBankCsvContentLabel,
              maxLines: 10,
            ),
            if (_error != null) ...[
              const SizedBox(height: LumenSpacing.sm),
              Text(_error!, style: const TextStyle(color: LumenColors.danger, fontSize: 12)),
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
              : Text(l10n.questionBankImportButton),
        ),
      ],
    );
  }
}
