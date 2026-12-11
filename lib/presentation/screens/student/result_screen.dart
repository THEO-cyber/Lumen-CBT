import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/application/attempts/load_result_details_use_case.dart';
import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/logout_app_bar_action.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// A released result (FR-RS-01..04): the score, and - unless the exam's
/// release policy is `scoreOnly` - a per-question corrections breakdown.
class ResultScreen extends ConsumerWidget {
  const ResultScreen({required this.result, super.key});

  final ExamResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.resultWord), actions: const [LogoutAppBarAction()]),
      body: FutureBuilder(
        future: ref.read(loadResultDetailsUseCaseProvider).call(result: result),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final outcome = snapshot.data!;
          if (outcome.isErr) {
            return Center(child: Text(outcome.failureOrNull!.message));
          }
          final details = outcome.valueOrNull!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(LumenSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ScoreCard(details: details),
                if (details.breakdown.isNotEmpty) ...[
                  const SizedBox(height: LumenSpacing.lg),
                  Text(l10n.resultCorrectionsHeading, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: LumenSpacing.sm),
                  for (final item in details.breakdown)
                    Padding(
                      padding: const EdgeInsets.only(bottom: LumenSpacing.sm),
                      child: _BreakdownCard(item: item),
                    ),
                ],
                const SizedBox(height: LumenSpacing.md),
                OutlinedButton(
                  onPressed: () => context.go('/student'),
                  child: Text(l10n.resultBackToHome),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.details});

  final ResultDetails details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final result = details.result;
    final passColor = result.isPass ? LumenColors.success : LumenColors.danger;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LumenSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              details.exam?.title ?? l10n.resultWord,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: LumenSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${result.score.toStringAsFixed(1)} / ${result.maxScore.toStringAsFixed(1)}',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(width: LumenSpacing.sm),
                Text('(${result.percentage.toStringAsFixed(1)}%)', style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
            const SizedBox(height: LumenSpacing.sm),
            Wrap(
              spacing: LumenSpacing.sm,
              runSpacing: LumenSpacing.xs,
              children: [
                Chip(label: Text(l10n.resultGradeLabel(result.grade))),
                Chip(
                  label: Text(result.isPass ? l10n.destPass : l10n.destNotPass),
                  backgroundColor: passColor.withValues(alpha: 0.12),
                  labelStyle: TextStyle(color: passColor, fontWeight: FontWeight.w600),
                ),
                Chip(label: Text(l10n.resultTimeUsed(_formatDuration(result.timeUsedSec, l10n)))),
              ],
            ),
            if (result.remark != null) ...[
              const SizedBox(height: LumenSpacing.sm),
              Text(result.remark!, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds, AppLocalizations l10n) {
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;
    return l10n.resultDurationFormat(minutes, remaining);
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.item});

  final QuestionBreakdown item;

  @override
  Widget build(BuildContext context) {
    final question = item.question;
    final awarded = item.marksAwarded;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LumenSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(question.stem, style: Theme.of(context).textTheme.titleMedium),
                ),
                const SizedBox(width: LumenSpacing.sm),
                _MarksBadge(awarded: awarded, available: item.marksAvailable),
              ],
            ),
            const SizedBox(height: LumenSpacing.sm),
            _AnswerDetail(item: item),
            if (question.explanation != null && question.explanation!.isNotEmpty) ...[
              const SizedBox(height: LumenSpacing.sm),
              Container(
                padding: const EdgeInsets.all(LumenSpacing.sm),
                decoration: BoxDecoration(
                  color: LumenColors.background,
                  borderRadius: BorderRadius.circular(LumenRadius.sm),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_outline, size: 18, color: LumenColors.textSecondary),
                    const SizedBox(width: LumenSpacing.xs),
                    Expanded(child: Text(question.explanation!, style: Theme.of(context).textTheme.bodySmall)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MarksBadge extends StatelessWidget {
  const _MarksBadge({required this.awarded, required this.available});

  final double? awarded;
  final double available;

  @override
  Widget build(BuildContext context) {
    final isFull = awarded != null && awarded! >= available && available > 0;
    final isZero = awarded == null || awarded == 0;
    final color = isFull ? LumenColors.success : (isZero ? LumenColors.danger : LumenColors.warning);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.xs, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(LumenRadius.sm)),
      child: Text(
        '${(awarded ?? 0).toStringAsFixed(1)} / ${available.toStringAsFixed(1)}',
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// What the student answered, rendered per question type, alongside the
/// correct answer where one applies.
class _AnswerDetail extends StatelessWidget {
  const _AnswerDetail({required this.item});

  final QuestionBreakdown item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final question = item.question;
    if (question.isChoiceBased) {
      final selected = switch (item.answer?.response) {
        ChoiceResponse(selectedOptionIds: final ids) => ids,
        _ => const <String>{},
      };
      final options = [...question.options]..sort((a, b) => a.order.compareTo(b.order));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final option in options) _ChoiceRow(option: option, wasSelected: selected.contains(option.id)),
        ],
      );
    }

    switch (question.type) {
      case QuestionType.fillIn:
        final answerText = switch (item.answer?.response) {
          FillInResponse(text: final t) => t,
          _ => '',
        };
        final accepted = question.answerKey is FillInAnswerKey
            ? (question.answerKey as FillInAnswerKey).acceptedAnswers
            : const <String>[];
        return _TextAnswerDetail(
          studentAnswer: answerText.isEmpty ? l10n.resultLeftBlank : answerText,
          isCorrect: item.isFullMarks,
          correctAnswer: accepted.isEmpty ? null : accepted.join(' / '),
        );
      case QuestionType.numeric:
        final value = switch (item.answer?.response) {
          NumericResponse(value: final v) => v,
          _ => null,
        };
        final key = question.answerKey;
        final correct = key is NumericAnswerKey ? key.value.toString() : null;
        return _TextAnswerDetail(
          studentAnswer: value?.toString() ?? l10n.resultLeftBlank,
          isCorrect: item.isFullMarks,
          correctAnswer: correct,
        );
      case QuestionType.matching:
        final pairs = switch (item.answer?.response) {
          MatchingResponse(pairs: final p) => p,
          _ => const <String, String>{},
        };
        final lefts = question.options.where((o) => o.matchGroup == 'left').toList()
          ..sort((a, b) => a.order.compareTo(b.order));
        final optionsById = {for (final o in question.options) o.id: o};
        final key = question.answerKey;
        final correctPairs = key is MatchingAnswerKey ? key.correctPairs : const <String, String>{};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final left in lefts)
              Builder(builder: (context) {
                final chosenId = pairs[left.id];
                final chosen = chosenId != null ? optionsById[chosenId]?.text : null;
                final correctId = correctPairs[left.id];
                final correctText = correctId != null ? optionsById[correctId]?.text : null;
                final isRowCorrect = chosenId != null && chosenId == correctId;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Icon(
                        isRowCorrect ? Icons.check_circle : Icons.cancel,
                        size: 16,
                        color: isRowCorrect ? LumenColors.success : LumenColors.danger,
                      ),
                      const SizedBox(width: LumenSpacing.xs),
                      Expanded(child: Text('${left.text}  ->  ${chosen ?? l10n.resultNoMatchChosen}')),
                      if (!isRowCorrect && correctText != null)
                        Text(l10n.resultCorrectAnswerInline(correctText), style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                );
              }),
          ],
        );
      case QuestionType.essay:
        final text = switch (item.answer?.response) {
          EssayResponse(text: final t) => t,
          _ => '',
        };
        return Text(
          text.isEmpty ? l10n.resultLeftBlank : text,
          style: Theme.of(context).textTheme.bodyMedium,
        );
      case QuestionType.singleChoice:
      case QuestionType.multiSelect:
      case QuestionType.trueFalse:
        return const SizedBox.shrink(); // handled by isChoiceBased above
    }
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({required this.option, required this.wasSelected});

  final QuestionOption option;
  final bool wasSelected;

  @override
  Widget build(BuildContext context) {
    final isWrongPick = wasSelected && !option.isCorrect;
    final color = option.isCorrect
        ? LumenColors.success
        : isWrongPick
            ? LumenColors.danger
            : LumenColors.textSecondary;
    final icon = option.isCorrect
        ? Icons.check_circle
        : isWrongPick
            ? Icons.cancel
            : (wasSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: LumenSpacing.xs),
          Expanded(
            child: Text(
              '${option.label}. ${option.text}',
              style: TextStyle(color: color, fontWeight: wasSelected ? FontWeight.w600 : null),
            ),
          ),
        ],
      ),
    );
  }
}

class _TextAnswerDetail extends StatelessWidget {
  const _TextAnswerDetail({required this.studentAnswer, required this.isCorrect, this.correctAnswer});

  final String studentAnswer;
  final bool isCorrect;
  final String? correctAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isCorrect ? Icons.check_circle : Icons.cancel,
              size: 18,
              color: isCorrect ? LumenColors.success : LumenColors.danger,
            ),
            const SizedBox(width: LumenSpacing.xs),
            Expanded(child: Text(l10n.resultYourAnswer(studentAnswer))),
          ],
        ),
        if (!isCorrect && correctAnswer != null) ...[
          const SizedBox(height: 4),
          Text(l10n.resultCorrectAnswer(correctAnswer!), style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }
}
