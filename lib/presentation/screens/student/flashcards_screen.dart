import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// Self-study mode over the question bank: no attempt, no grading, no
/// record kept - a student picks a subject (and optionally a topic or
/// difficulty) and flips through its questions at their own pace, with
/// the correct answer and any teaching explanation revealed on demand.
class FlashcardsScreen extends ConsumerStatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  ConsumerState<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends ConsumerState<FlashcardsScreen> {
  List<Subject> _subjects = [];
  List<Topic> _topics = [];
  String? _subjectId;
  String? _topicId;
  Difficulty? _difficulty;
  List<Question> _deck = [];
  int _index = 0;
  bool _revealed = false;
  bool _loadingSubjects = true;
  bool _loadingDeck = false;
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    final subjects = await ref.read(academicRepositoryProvider).listSubjects();
    if (!mounted) return;
    setState(() {
      _subjects = subjects;
      _loadingSubjects = false;
    });
  }

  Future<void> _onSubjectChanged(String? subjectId) async {
    setState(() {
      _subjectId = subjectId;
      _topics = [];
      _topicId = null;
    });
    if (subjectId == null) return;
    final topics = await ref.read(academicRepositoryProvider).listTopics(subjectId);
    if (!mounted) return;
    setState(() => _topics = topics);
  }

  Future<void> _startSession() async {
    final subjectId = _subjectId;
    if (subjectId == null) return;
    setState(() => _loadingDeck = true);
    final questions = await ref.read(questionRepositoryProvider).listBySubject(
          subjectId,
          topicId: _topicId,
          difficulty: _difficulty,
        );
    final deck = [...questions]..shuffle();
    if (!mounted) return;
    setState(() {
      _deck = deck;
      _index = 0;
      _revealed = false;
      _loadingDeck = false;
      _searched = true;
    });
  }

  void _next() => setState(() {
        _index = (_index + 1) % _deck.length;
        _revealed = false;
      });

  void _previous() => setState(() {
        _index = (_index - 1 + _deck.length) % _deck.length;
        _revealed = false;
      });

  void _reshuffle() => setState(() {
        _deck = [..._deck]..shuffle();
        _index = 0;
        _revealed = false;
      });

  void _endSession() => setState(() {
        _deck = [];
        _searched = false;
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _loadingSubjects
        ? const Center(child: CircularProgressIndicator())
        : _deck.isEmpty
            ? _buildSetup(l10n)
            : _buildStudy(l10n);
  }

  Widget _buildSetup(AppLocalizations l10n) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(LumenSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.flashcardsSetupTitle, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: LumenSpacing.xs),
              Text(l10n.flashcardsSetupSubtitle, style: const TextStyle(color: LumenColors.textSecondary)),
              const SizedBox(height: LumenSpacing.lg),
              DropdownButtonFormField<String>(
                initialValue: _subjectId,
                decoration: InputDecoration(labelText: l10n.flashcardsSubjectLabel),
                items: [
                  for (final subject in _subjects)
                    DropdownMenuItem(value: subject.id, child: Text(subject.name)),
                ],
                onChanged: _onSubjectChanged,
              ),
              const SizedBox(height: LumenSpacing.md),
              DropdownButtonFormField<String?>(
                initialValue: _topicId,
                decoration: InputDecoration(labelText: l10n.flashcardsTopicLabel),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.flashcardsAnyTopic)),
                  for (final topic in _topics) DropdownMenuItem(value: topic.id, child: Text(topic.name)),
                ],
                onChanged: _subjectId == null ? null : (value) => setState(() => _topicId = value),
              ),
              const SizedBox(height: LumenSpacing.md),
              DropdownButtonFormField<Difficulty?>(
                initialValue: _difficulty,
                decoration: InputDecoration(labelText: l10n.flashcardsDifficultyLabel),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.flashcardsAnyDifficulty)),
                  DropdownMenuItem(value: Difficulty.easy, child: Text(l10n.difficultyEasy)),
                  DropdownMenuItem(value: Difficulty.medium, child: Text(l10n.difficultyMedium)),
                  DropdownMenuItem(value: Difficulty.hard, child: Text(l10n.difficultyHard)),
                ],
                onChanged: (value) => setState(() => _difficulty = value),
              ),
              const SizedBox(height: LumenSpacing.lg),
              if (_loadingDeck)
                const Center(child: CircularProgressIndicator())
              else
                ElevatedButton(
                  onPressed: _subjectId == null ? null : _startSession,
                  child: Text(l10n.flashcardsStartButton),
                ),
              if (_searched) ...[
                const SizedBox(height: LumenSpacing.md),
                Text(l10n.flashcardsNoneFound, style: const TextStyle(color: LumenColors.danger)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudy(AppLocalizations l10n) {
    final question = _deck[_index];
    final topic = question.topicId == null
        ? null
        : _topics.where((t) => t.id == question.topicId).firstOrNull;
    return Padding(
      padding: const EdgeInsets.all(LumenSpacing.lg),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                l10n.flashcardsCardOf(_index + 1, _deck.length),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _endSession,
                icon: const Icon(Icons.close),
                label: Text(l10n.flashcardsEndSession),
              ),
            ],
          ),
          const SizedBox(height: LumenSpacing.md),
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: _FlashcardFace(
                    question: question,
                    revealed: _revealed,
                    studyTip: topic?.studyTip,
                    onTap: () => setState(() => _revealed = !_revealed),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: LumenSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(onPressed: _previous, child: Text(l10n.flashcardsPrevious)),
              const SizedBox(width: LumenSpacing.sm),
              FilledButton(
                onPressed: () => setState(() => _revealed = !_revealed),
                child: Text(_revealed ? l10n.flashcardsHideAnswer : l10n.flashcardsShowAnswer),
              ),
              const SizedBox(width: LumenSpacing.sm),
              OutlinedButton(onPressed: _next, child: Text(l10n.flashcardsNext)),
            ],
          ),
          const SizedBox(height: LumenSpacing.sm),
          TextButton.icon(
            onPressed: _reshuffle,
            icon: const Icon(Icons.shuffle),
            label: Text(l10n.flashcardsShuffle),
          ),
        ],
      ),
    );
  }
}

class _FlashcardFace extends StatelessWidget {
  const _FlashcardFace({
    required this.question,
    required this.revealed,
    required this.studyTip,
    required this.onTap,
  });

  final Question question;
  final bool revealed;
  final String? studyTip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(LumenSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(question.stem, style: Theme.of(context).textTheme.titleLarge),
              if (question.isChoiceBased) ...[
                const SizedBox(height: LumenSpacing.md),
                for (final option in [...question.options]..sort((a, b) => a.order.compareTo(b.order)))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          revealed && option.isCorrect ? Icons.check_circle : Icons.circle_outlined,
                          size: 18,
                          color: revealed && option.isCorrect ? LumenColors.success : LumenColors.textSecondary,
                        ),
                        const SizedBox(width: LumenSpacing.xs),
                        Expanded(
                          child: Text(
                            '${option.label}. ${option.text}',
                            style: TextStyle(
                              fontWeight: revealed && option.isCorrect ? FontWeight.w600 : null,
                              color: revealed && option.isCorrect ? LumenColors.success : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              if (!revealed) ...[
                const SizedBox(height: LumenSpacing.lg),
                Text(
                  l10n.flashcardsTapToReveal,
                  style: const TextStyle(color: LumenColors.textSecondary, fontStyle: FontStyle.italic),
                ),
              ],
              if (revealed) ...[
                const Divider(height: LumenSpacing.lg),
                if (!question.isChoiceBased) ...[
                  Text(l10n.flashcardsAnswerLabel, style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: LumenSpacing.xs),
                  Text(_correctAnswerSummary(question, l10n)),
                ],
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
                        Expanded(child: Text(question.explanation!)),
                      ],
                    ),
                  ),
                ],
              ],
              if (studyTip != null && studyTip!.isNotEmpty) ...[
                const SizedBox(height: LumenSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.tips_and_updates_outlined, size: 18, color: LumenColors.textSecondary),
                    const SizedBox(width: LumenSpacing.xs),
                    Expanded(
                      child: Text(studyTip!, style: Theme.of(context).textTheme.bodySmall),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _correctAnswerSummary(Question question, AppLocalizations l10n) {
    switch (question.type) {
      case QuestionType.fillIn:
        final key = question.answerKey;
        return key is FillInAnswerKey && key.acceptedAnswers.isNotEmpty
            ? key.acceptedAnswers.join(' / ')
            : l10n.flashcardsAnswerNotSpecified;
      case QuestionType.numeric:
        final key = question.answerKey;
        if (key is NumericAnswerKey) {
          return key.tolerance > 0 ? '${key.value} (+/- ${key.tolerance})' : key.value.toString();
        }
        return l10n.flashcardsAnswerNotSpecified;
      case QuestionType.matching:
        final key = question.answerKey;
        if (key is MatchingAnswerKey) {
          final optionsById = {for (final o in question.options) o.id: o};
          return key.correctPairs.entries
              .map((e) => '${optionsById[e.key]?.text ?? e.key} -> ${optionsById[e.value]?.text ?? e.value}')
              .join('\n');
        }
        return l10n.flashcardsAnswerNotSpecified;
      case QuestionType.essay:
        return question.explanation != null && question.explanation!.isNotEmpty
            ? l10n.flashcardsEssayWithNotes
            : l10n.flashcardsEssayNoNotes;
      case QuestionType.singleChoice:
      case QuestionType.multiSelect:
      case QuestionType.trueFalse:
        return ''; // shown inline on the options above
    }
  }
}
