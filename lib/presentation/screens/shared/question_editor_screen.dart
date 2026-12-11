import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/core/failures.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/core_providers.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/label_helpers.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// FR-EX-01/02: creates or edits one bank question. The question's
/// [QuestionType] can only be chosen when creating - changing the type of
/// an existing question would mean discarding its options/answer key
/// wholesale anyway, so the honest action is to make a new one instead.
class QuestionEditorScreen extends ConsumerStatefulWidget {
  const QuestionEditorScreen({required this.subjectId, this.existing, super.key});

  final String subjectId;
  final Question? existing;

  @override
  ConsumerState<QuestionEditorScreen> createState() => _QuestionEditorScreenState();
}

class _OptionDraft {
  _OptionDraft({required this.id, required this.text, this.isCorrect = false});
  final String id;
  String text;
  bool isCorrect;
}

class _QuestionEditorScreenState extends ConsumerState<QuestionEditorScreen> {
  late QuestionType _type;
  final _stemController = TextEditingController();
  final _marksController = TextEditingController(text: '1');
  final _explanationController = TextEditingController();
  Difficulty _difficulty = Difficulty.medium;
  String? _topicId;
  List<Topic> _topics = [];

  // Choice-based.
  final List<_OptionDraft> _options = [];

  // fillIn.
  final List<TextEditingController> _acceptedAnswers = [];

  // numeric.
  final _numericValueController = TextEditingController();
  final _numericToleranceController = TextEditingController(text: '0');

  // matching: parallel left/right text controllers, paired by index.
  final List<TextEditingController> _matchLeft = [];
  final List<TextEditingController> _matchRight = [];

  // essay.
  final _rubricController = TextEditingController();

  bool _saving = false;
  String? _error;
  bool _seededTypeFields = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _type = existing?.type ?? QuestionType.singleChoice;
    _stemController.text = existing?.stem ?? '';
    _marksController.text = (existing?.marks ?? 1).toString();
    _explanationController.text = existing?.explanation ?? '';
    _difficulty = existing?.difficulty ?? Difficulty.medium;
    _topicId = existing?.topicId;
    _loadTopics();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Needs AppLocalizations (for the trueFalse default option labels),
    // which is unsafe to look up from initState() itself - see the
    // framework's own guidance on this. Guarded to run exactly once: this
    // runs again on every dependency change (e.g. a locale switch), and
    // re-seeding would duplicate the options it adds.
    if (!_seededTypeFields) {
      _seededTypeFields = true;
      _seedTypeSpecificFields(widget.existing);
    }
  }

  void _seedTypeSpecificFields(Question? existing) {
    final l10n = AppLocalizations.of(context)!;
    switch (_type) {
      case QuestionType.singleChoice:
      case QuestionType.multiSelect:
        if (existing != null) {
          for (final o in existing.options) {
            _options.add(_OptionDraft(id: o.id, text: o.text, isCorrect: o.isCorrect));
          }
        } else {
          _options.addAll([_OptionDraft(id: _newId(), text: ''), _OptionDraft(id: _newId(), text: '')]);
        }
      case QuestionType.trueFalse:
        if (existing != null && existing.options.length == 2) {
          for (final o in existing.options) {
            _options.add(_OptionDraft(id: o.id, text: o.text, isCorrect: o.isCorrect));
          }
        } else {
          _options.addAll([
            _OptionDraft(id: _newId(), text: l10n.questionEditorTrueOption, isCorrect: true),
            _OptionDraft(id: _newId(), text: l10n.questionEditorFalseOption),
          ]);
        }
      case QuestionType.fillIn:
        final key = existing?.answerKey;
        final accepted = key is FillInAnswerKey ? key.acceptedAnswers : const <String>[''];
        for (final a in accepted.isEmpty ? [''] : accepted) {
          _acceptedAnswers.add(TextEditingController(text: a));
        }
      case QuestionType.numeric:
        final key = existing?.answerKey;
        if (key is NumericAnswerKey) {
          _numericValueController.text = key.value.toString();
          _numericToleranceController.text = key.tolerance.toString();
        }
      case QuestionType.matching:
        final key = existing?.answerKey;
        if (existing != null && key is MatchingAnswerKey) {
          final lefts = existing.options.where((o) => o.matchGroup == 'left').toList()
            ..sort((a, b) => a.order.compareTo(b.order));
          final rightsById = {for (final o in existing.options.where((o) => o.matchGroup == 'right')) o.id: o};
          for (final left in lefts) {
            _matchLeft.add(TextEditingController(text: left.text));
            final rightId = key.correctPairs[left.id];
            _matchRight.add(TextEditingController(text: rightsById[rightId]?.text ?? ''));
          }
        }
        if (_matchLeft.isEmpty) {
          _matchLeft.addAll([TextEditingController(), TextEditingController()]);
          _matchRight.addAll([TextEditingController(), TextEditingController()]);
        }
      case QuestionType.essay:
        final key = existing?.answerKey;
        _rubricController.text = key is EssayAnswerKey ? (key.rubric ?? '') : '';
    }
  }

  String _newId() => ref.read(idGeneratorProvider).generate();

  Future<void> _loadTopics() async {
    final topics = await ref.read(academicRepositoryProvider).listTopics(widget.subjectId);
    if (!mounted) return;
    setState(() => _topics = topics);
  }

  @override
  void dispose() {
    _stemController.dispose();
    _marksController.dispose();
    _explanationController.dispose();
    _numericValueController.dispose();
    _numericToleranceController.dispose();
    _rubricController.dispose();
    for (final c in _acceptedAnswers) {
      c.dispose();
    }
    for (final c in [..._matchLeft, ..._matchRight]) {
      c.dispose();
    }
    super.dispose();
  }

  Question _buildQuestion() {
    final now = ref.read(clockProvider).now();
    final marks = double.tryParse(_marksController.text.trim()) ?? 0;
    final options = <QuestionOption>[];
    AnswerKey? answerKey;

    switch (_type) {
      case QuestionType.singleChoice:
      case QuestionType.multiSelect:
      case QuestionType.trueFalse:
        for (var i = 0; i < _options.length; i++) {
          final draft = _options[i];
          options.add(QuestionOption(
            id: draft.id,
            questionId: widget.existing?.id ?? '',
            label: String.fromCharCode('A'.codeUnitAt(0) + i),
            text: draft.text.trim(),
            isCorrect: draft.isCorrect,
            order: i,
          ));
        }
      case QuestionType.fillIn:
        answerKey = FillInAnswerKey(
          _acceptedAnswers.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList(),
        );
      case QuestionType.numeric:
        answerKey = NumericAnswerKey(
          value: double.tryParse(_numericValueController.text.trim()) ?? 0,
          tolerance: double.tryParse(_numericToleranceController.text.trim()) ?? 0,
        );
      case QuestionType.matching:
        final correctPairs = <String, String>{};
        for (var i = 0; i < _matchLeft.length; i++) {
          final leftText = _matchLeft[i].text.trim();
          final rightText = _matchRight[i].text.trim();
          if (leftText.isEmpty || rightText.isEmpty) continue;
          final leftId = '${widget.existing?.id ?? _newId()}-l$i';
          final rightId = '${widget.existing?.id ?? _newId()}-r$i';
          options.add(QuestionOption(
            id: leftId,
            questionId: widget.existing?.id ?? '',
            label: String.fromCharCode('A'.codeUnitAt(0) + i),
            text: leftText,
            isCorrect: false,
            order: i,
            matchGroup: 'left',
          ));
          options.add(QuestionOption(
            id: rightId,
            questionId: widget.existing?.id ?? '',
            label: (i + 1).toString(),
            text: rightText,
            isCorrect: false,
            order: i,
            matchGroup: 'right',
          ));
          correctPairs[leftId] = rightId;
        }
        answerKey = MatchingAnswerKey(correctPairs);
      case QuestionType.essay:
        final rubric = _rubricController.text.trim();
        answerKey = EssayAnswerKey(rubric: rubric.isEmpty ? null : rubric);
    }

    return Question(
      id: widget.existing?.id ?? _newId(),
      subjectId: widget.subjectId,
      type: _type,
      stem: _stemController.text.trim(),
      marks: marks,
      difficulty: _difficulty,
      topicId: _topicId,
      explanation: _explanationController.text.trim().isEmpty ? null : _explanationController.text.trim(),
      answerKey: answerKey,
      options: options,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final question = _buildQuestion();
    final result = widget.existing == null
        ? await ref.read(createQuestionUseCaseProvider).call(question: question)
        : await ref.read(updateQuestionUseCaseProvider).call(question: question);
    if (!mounted) return;
    if (result.isErr) {
      final failure = result.failureOrNull!;
      final details = failure is ValidationFailure && failure.fieldErrors.isNotEmpty
          ? ': ${failure.fieldErrors.values.join('; ')}'
          : '';
      setState(() {
        _saving = false;
        _error = '${failure.message}$details';
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? l10n.questionEditorNewTitle : l10n.questionEditorEditTitle),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LumenSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.existing == null)
                  DropdownButtonFormField<QuestionType>(
                    initialValue: _type,
                    decoration: InputDecoration(labelText: l10n.questionEditorTypeLabel),
                    items: [
                      for (final t in QuestionType.values)
                        DropdownMenuItem(value: t, child: Text(questionTypeLabel(l10n, t))),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _options.clear();
                        _acceptedAnswers.clear();
                        _matchLeft.clear();
                        _matchRight.clear();
                        _type = value;
                        _seedTypeSpecificFields(null);
                      });
                    },
                  )
                else
                  Text(
                    l10n.questionEditorTypeValue(questionTypeLabel(l10n, _type)),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                const SizedBox(height: LumenSpacing.md),
                TextField(
                  controller: _stemController,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: l10n.questionEditorStemLabel),
                ),
                const SizedBox(height: LumenSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _marksController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: l10n.questionEditorMarksLabel),
                      ),
                    ),
                    const SizedBox(width: LumenSpacing.sm),
                    Expanded(
                      child: DropdownButtonFormField<Difficulty>(
                        initialValue: _difficulty,
                        decoration: InputDecoration(labelText: l10n.flashcardsDifficultyLabel),
                        items: [
                          for (final d in Difficulty.values)
                            DropdownMenuItem(value: d, child: Text(difficultyLabel(l10n, d))),
                        ],
                        onChanged: (value) => setState(() => _difficulty = value ?? _difficulty),
                      ),
                    ),
                    const SizedBox(width: LumenSpacing.sm),
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        initialValue: _topicId,
                        decoration: InputDecoration(labelText: l10n.questionEditorTopicLabel),
                        items: [
                          DropdownMenuItem(value: null, child: Text(l10n.questionEditorTopicNone)),
                          for (final t in _topics) DropdownMenuItem(value: t.id, child: Text(t.name)),
                        ],
                        onChanged: (value) => setState(() => _topicId = value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LumenSpacing.md),
                TextField(
                  controller: _explanationController,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: l10n.questionEditorExplanationLabel),
                ),
                const SizedBox(height: LumenSpacing.lg),
                _buildTypeSpecificEditor(),
                if (_error != null) ...[
                  const SizedBox(height: LumenSpacing.md),
                  Text(_error!, style: const TextStyle(color: LumenColors.danger)),
                ],
                const SizedBox(height: LumenSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                      child: Text(l10n.commonCancel),
                    ),
                    const SizedBox(width: LumenSpacing.sm),
                    ElevatedButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(l10n.questionEditorSaveButton),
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

  Widget _buildTypeSpecificEditor() {
    final l10n = AppLocalizations.of(context)!;
    switch (_type) {
      case QuestionType.singleChoice:
      case QuestionType.trueFalse:
      case QuestionType.multiSelect:
        final isMulti = _type == QuestionType.multiSelect;
        final fixedCount = _type == QuestionType.trueFalse;
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.questionEditorOptionsHeading, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: LumenSpacing.xs),
            for (var i = 0; i < _options.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text('${String.fromCharCode(65 + i)}.', textAlign: TextAlign.center),
                    ),
                    Expanded(
                      child: TextFormField(
                        initialValue: _options[i].text,
                        enabled: !fixedCount,
                        onChanged: (value) => _options[i].text = value,
                        decoration: InputDecoration(hintText: l10n.questionEditorOptionTextHint),
                      ),
                    ),
                    const SizedBox(width: LumenSpacing.sm),
                    isMulti
                        ? Checkbox(
                            value: _options[i].isCorrect,
                            onChanged: (checked) => setState(() => _options[i].isCorrect = checked ?? false),
                          )
                        : Radio<int>(value: i),
                    if (!fixedCount)
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: _options.length <= 2
                            ? null
                            : () => setState(() => _options.removeAt(i)),
                      ),
                  ],
                ),
              ),
            if (!fixedCount)
              TextButton.icon(
                onPressed: () => setState(() => _options.add(_OptionDraft(id: _newId(), text: ''))),
                icon: const Icon(Icons.add),
                label: Text(l10n.questionEditorAddOption),
              ),
          ],
        );
        if (isMulti) return content;
        final selected = _options.indexWhere((o) => o.isCorrect);
        return RadioGroup<int>(
          groupValue: selected == -1 ? null : selected,
          onChanged: (value) => setState(() {
            for (final o in _options) {
              o.isCorrect = false;
            }
            if (value != null) _options[value].isCorrect = true;
          }),
          child: content,
        );
      case QuestionType.fillIn:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.questionEditorAcceptedAnswersHeading, style: Theme.of(context).textTheme.titleMedium),
            Text(
              l10n.questionEditorAcceptedAnswersHint,
              style: const TextStyle(color: LumenColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: LumenSpacing.xs),
            for (var i = 0; i < _acceptedAnswers.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _acceptedAnswers[i],
                        decoration: InputDecoration(hintText: l10n.questionEditorAcceptedAnswerHint),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: _acceptedAnswers.length <= 1
                          ? null
                          : () => setState(() => _acceptedAnswers.removeAt(i).dispose()),
                    ),
                  ],
                ),
              ),
            TextButton.icon(
              onPressed: () => setState(() => _acceptedAnswers.add(TextEditingController())),
              icon: const Icon(Icons.add),
              label: Text(l10n.questionEditorAddAcceptedAnswer),
            ),
          ],
        );
      case QuestionType.numeric:
        return Row(
          children: [
            Expanded(
              child: TextField(
                controller: _numericValueController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                decoration: InputDecoration(labelText: l10n.questionEditorCorrectValueLabel),
              ),
            ),
            const SizedBox(width: LumenSpacing.sm),
            Expanded(
              child: TextField(
                controller: _numericToleranceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l10n.questionEditorToleranceLabel),
              ),
            ),
          ],
        );
      case QuestionType.matching:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.questionEditorMatchingPairsHeading, style: Theme.of(context).textTheme.titleMedium),
            Text(
              l10n.questionEditorMatchingPairsHint,
              style: const TextStyle(color: LumenColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: LumenSpacing.xs),
            for (var i = 0; i < _matchLeft.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _matchLeft[i],
                        decoration: InputDecoration(hintText: l10n.questionEditorLeftItemHint),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: LumenSpacing.xs),
                      child: Icon(Icons.arrow_forward, size: 16),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _matchRight[i],
                        decoration: InputDecoration(hintText: l10n.questionEditorRightItemHint),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: _matchLeft.length <= 2
                          ? null
                          : () => setState(() {
                                _matchLeft.removeAt(i).dispose();
                                _matchRight.removeAt(i).dispose();
                              }),
                    ),
                  ],
                ),
              ),
            TextButton.icon(
              onPressed: () => setState(() {
                _matchLeft.add(TextEditingController());
                _matchRight.add(TextEditingController());
              }),
              icon: const Icon(Icons.add),
              label: Text(l10n.questionEditorAddPair),
            ),
          ],
        );
      case QuestionType.essay:
        return TextField(
          controller: _rubricController,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: l10n.questionEditorRubricLabel,
            alignLabelWithHint: true,
          ),
        );
    }
  }
}
