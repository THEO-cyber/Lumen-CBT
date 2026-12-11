import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/core/failures.dart';
import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/csv_import_field.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// FR-RS-09: records results for an assessment that was not taken through
/// Lumen's CBT engine (a paper exam, a practical, ...), in bulk from a
/// CSV - results created this way flow into the same per-student result
/// history as CBT attempts, each tagged `source: upload`.
class ResultsUploadScreen extends ConsumerStatefulWidget {
  const ResultsUploadScreen({super.key});

  @override
  ConsumerState<ResultsUploadScreen> createState() => _ResultsUploadScreenState();
}

class _ResultsUploadScreenState extends ConsumerState<ResultsUploadScreen> {
  static const _template = 'examNumber,score,remark';

  final _titleController = TextEditingController();
  final _maxScoreController = TextEditingController(text: '20');
  final _passMarkController = TextEditingController();
  final _csvController = TextEditingController();

  bool _submitting = false;
  String? _error;
  List<ExamResult>? _lastImport;

  @override
  void dispose() {
    _titleController.dispose();
    _maxScoreController.dispose();
    _passMarkController.dispose();
    _csvController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _submitting = true;
      _error = null;
      _lastImport = null;
    });
    final maxScore = double.tryParse(_maxScoreController.text.trim());
    if (maxScore == null) {
      setState(() {
        _submitting = false;
        _error = l10n.resultsUploadMaxScoreError;
      });
      return;
    }
    final passMark = double.tryParse(_passMarkController.text.trim());

    final result = await ref.read(importResultsCsvUseCaseProvider).call(
          assessmentTitle: _titleController.text.trim(),
          maxScore: maxScore,
          csvContent: _csvController.text,
          passMark: passMark,
        );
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
    setState(() {
      _submitting = false;
      _lastImport = result.valueOrNull;
      _csvController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(LumenSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                Text(
                  l10n.resultsUploadIntro,
                  style: const TextStyle(color: LumenColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: LumenSpacing.md),
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(labelText: l10n.resultsUploadAssessmentTitleLabel),
                ),
                const SizedBox(height: LumenSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _maxScoreController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: l10n.resultsUploadMaxScoreLabel),
                      ),
                    ),
                    const SizedBox(width: LumenSpacing.sm),
                    Expanded(
                      child: TextField(
                        controller: _passMarkController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: l10n.resultsUploadPassMarkLabel,
                          hintText: l10n.resultsUploadPassMarkHint,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LumenSpacing.md),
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
                const SizedBox(height: LumenSpacing.xs),
                CsvImportField(
                  controller: _csvController,
                  labelText: l10n.questionBankCsvContentLabel,
                  maxLines: 10,
                ),
                if (_error != null) ...[
                  const SizedBox(height: LumenSpacing.sm),
                  Text(_error!, style: const TextStyle(color: LumenColors.danger, fontSize: 12)),
                ],
                if (_lastImport != null) ...[
                  const SizedBox(height: LumenSpacing.sm),
                  Text(
                    l10n.resultsUploadImportedCount(_lastImport!.length),
                    style: const TextStyle(color: LumenColors.success, fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: LumenSpacing.md),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(l10n.questionBankImportButton),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }
}
