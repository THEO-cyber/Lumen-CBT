import 'dart:async';

import 'package:flutter/material.dart' hide NavigationMode;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:window_manager/window_manager.dart';

import 'package:lumen/application/attempts/load_attempt_session_use_case.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/core_providers.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/services/exam_lockdown_controller.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';
import 'package:lumen/presentation/widgets/basic_calculator.dart';

/// The timed, full-screen exam-delivery UI (section 7.1, FR-TK-01..13):
/// starts/resumes the attempt, autosaves every answer, enforces the
/// exam's navigation mode, counts down to the deadline with a client-side
/// auto-submit safety net, and tracks OS focus loss.
class ExamTakingScreen extends ConsumerStatefulWidget {
  const ExamTakingScreen({required this.examId, super.key});

  final String examId;

  @override
  ConsumerState<ExamTakingScreen> createState() => _ExamTakingScreenState();
}

class _ExamTakingScreenState extends ConsumerState<ExamTakingScreen>
    with WidgetsBindingObserver, WindowListener {
  AttemptSession? _session;
  String? _loadError;
  int _currentIndex = 0;
  Duration _remaining = Duration.zero;
  Timer? _ticker;
  bool _submitting = false;
  AppLifecycleState? _lastLifecycleState;
  late ExamLockdownController _lockdown;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    windowManager.addListener(this);
    // Captured now, not read again in dispose(): by the time dispose()
    // runs, this element's ref is already unusable.
    _lockdown = ref.read(examLockdownControllerProvider);
    _lockdown.enter();
    _bootstrap();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    windowManager.removeListener(this);
    _lockdown.exit();
    _ticker?.cancel();
    super.dispose();
  }

  /// The OS close button is intercepted while [enter] has put the window
  /// in preventClose mode; closing outright would kill the app mid-exam
  /// with no chance to warn the student that nothing gets submitted.
  @override
  void onWindowClose() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final shouldClose = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.examExitDialogTitle),
        content: Text(l10n.examExitDialogContent),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.examStay)),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.commonClose)),
        ],
      ),
    );
    if (shouldClose == true) {
      await windowManager.destroy();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final attemptId = _session?.attempt.id;
    final isFocusLoss = state == AppLifecycleState.inactive || state == AppLifecycleState.hidden;
    if (attemptId != null && isFocusLoss && _lastLifecycleState != state) {
      ref.read(recordFocusLossUseCaseProvider).call(attemptId: attemptId);
    }
    _lastLifecycleState = state;
  }

  Future<void> _bootstrap() async {
    final session = ref.read(sessionProvider);
    if (session is! StudentSession) return;

    final started = await ref
        .read(startAttemptUseCaseProvider)
        .call(examId: widget.examId, studentId: session.account.user.id);
    if (started.isErr) {
      if (mounted) setState(() => _loadError = started.failureOrNull!.message);
      return;
    }

    final loaded =
        await ref.read(loadAttemptSessionUseCaseProvider).call(attemptId: started.valueOrNull!.id);
    if (loaded.isErr) {
      if (mounted) setState(() => _loadError = loaded.failureOrNull!.message);
      return;
    }
    if (!mounted) return;

    final attemptSession = loaded.valueOrNull!;
    setState(() {
      _session = attemptSession;
      _remaining = attemptSession.attempt.remainingAt(ref.read(clockProvider).now());
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final session = _session;
    if (session == null || _submitting) return;
    final remaining = session.attempt.remainingAt(ref.read(clockProvider).now());
    setState(() => _remaining = remaining);
    if (remaining == Duration.zero) {
      _autoSubmit();
    }
  }

  Future<void> _autoSubmit() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    _ticker?.cancel();
    await ref.read(autoSubmitExpiredAttemptsUseCaseProvider).call();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.examTimeUpTitle),
        content: Text(l10n.examTimeUpContent),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonOk)),
        ],
      ),
    );
    if (!mounted) return;
    context.go('/student');
  }

  Future<void> _confirmAndSubmit() async {
    final session = _session;
    if (session == null || _submitting) return;
    final l10n = AppLocalizations.of(context)!;

    final answered = session.questions
        .where((eq) => !(session.answers[eq.questionId]?.response.isBlank ?? true))
        .length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.examSubmitDialogTitle),
        content: Text(l10n.examSubmitDialogContent(answered, session.questions.length)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.examSubmitConfirmButton)),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _submitting = true);
    _ticker?.cancel();
    final result = await ref.read(submitAttemptUseCaseProvider).call(attemptId: session.attempt.id);
    if (!mounted) return;
    if (result.isErr) {
      setState(() => _submitting = false);
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      return;
    }
    context.go('/student');
  }

  void _saveResponse(ExamQuestion eq, QuestionResponse response, {bool? isFlagged}) {
    final session = _session;
    if (session == null) return;
    final question = eq.snapshot!;
    final existing = session.answers[eq.questionId];
    final flagged = isFlagged ?? existing?.isFlagged ?? false;

    setState(() {
      final optimistic = Answer(
        id: existing?.id ?? '_pending-${eq.questionId}',
        attemptId: session.attempt.id,
        questionId: eq.questionId,
        questionType: question.type,
        response: response,
        isFlagged: flagged,
        savedAt: ref.read(clockProvider).now(),
        marksAwarded: existing?.marksAwarded,
      );
      _session = AttemptSession(
        attempt: session.attempt,
        exam: session.exam,
        questions: session.questions,
        answers: {...session.answers, eq.questionId: optimistic},
      );
    });

    ref
        .read(saveAnswerUseCaseProvider)
        .call(
          attemptId: session.attempt.id,
          questionId: eq.questionId,
          questionType: question.type,
          response: response,
          isFlagged: flagged,
        )
        .then((result) {
      if (result.isErr && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      }
    });
  }

  void _toggleFlag(ExamQuestion eq) {
    final session = _session;
    if (session == null) return;
    final existing = session.answers[eq.questionId];
    final response = existing?.response ?? blankResponseFor(eq.snapshot!.type);
    _saveResponse(eq, response, isFlagged: !(existing?.isFlagged ?? false));
  }

  void _goToIndex(int index) {
    final session = _session;
    if (session == null) return;
    if (session.exam.navigationMode == NavigationMode.forwardOnly && index < _currentIndex) {
      return;
    }
    if (index < 0 || index >= session.questions.length) return;
    setState(() => _currentIndex = index);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final session = _session;
    if (session == null) return KeyEventResult.ignored;
    final eq = session.questions[_currentIndex];
    final question = eq.snapshot!;
    if (!question.isChoiceBased) return KeyEventResult.ignored;

    final letters = {
      LogicalKeyboardKey.keyA: 'A',
      LogicalKeyboardKey.keyB: 'B',
      LogicalKeyboardKey.keyC: 'C',
      LogicalKeyboardKey.keyD: 'D',
      LogicalKeyboardKey.keyE: 'E',
    };
    final letter = letters[event.logicalKey];
    if (letter == null) return KeyEventResult.ignored;

    // Matched by the option's own label, not its position in the list:
    // options may be shown in a per-student shuffled order (see
    // LoadAttemptSessionUseCase), but each option keeps the same letter
    // next to it wherever it lands, so "press C" must always mean
    // "whichever option is labelled C", not "the third one on screen".
    QuestionOption? option;
    for (final candidate in question.options) {
      if (candidate.label.toUpperCase() == letter) {
        option = candidate;
        break;
      }
    }
    if (option == null) return KeyEventResult.ignored;

    final existing = session.answers[eq.questionId]?.response;
    final current = existing is ChoiceResponse ? existing.selectedOptionIds : const <String>{};
    final isMulti = question.type == QuestionType.multiSelect;
    final next = isMulti
        ? (current.contains(option.id) ? ({...current}..remove(option.id)) : ({...current}..add(option.id)))
        : {option.id};
    _saveResponse(eq, ChoiceResponse(next));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(LumenSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: LumenColors.danger, size: 40),
                const SizedBox(height: LumenSpacing.sm),
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: LumenSpacing.md),
                ElevatedButton(
                  onPressed: () => context.go('/student'),
                  child: Text(l10n.resultBackToHome),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final session = _session;
    if (session == null || _submitting) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final eq = session.questions[_currentIndex];
    final question = eq.snapshot!;
    final answer = session.answers[eq.questionId];
    final isLast = _currentIndex == session.questions.length - 1;
    final isFree = session.exam.navigationMode == NavigationMode.free;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(session.exam.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: l10n.calculatorTooltip,
            icon: const Icon(Icons.calculate_outlined),
            onPressed: () => showBasicCalculatorDialog(context),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.sm),
            child: Center(child: _CountdownBadge(remaining: _remaining)),
          ),
        ],
      ),
      body: Row(
        children: [
          if (isFree)
            _QuestionPalette(session: session, currentIndex: _currentIndex, onSelect: _goToIndex),
          Expanded(
            child: Focus(
              autofocus: true,
              onKeyEvent: _handleKey,
              child: Padding(
                padding: const EdgeInsets.all(LumenSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.examQuestionOf(_currentIndex + 1, session.questions.length),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(
                          l10n.examMarksLabel(_formatMarks(eq.marksFor(question))),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: LumenSpacing.sm),
                        IconButton(
                          tooltip: (answer?.isFlagged ?? false) ? l10n.examUnflagTooltip : l10n.examFlagTooltip,
                          icon: Icon(
                            (answer?.isFlagged ?? false) ? Icons.flag : Icons.flag_outlined,
                            color: (answer?.isFlagged ?? false) ? LumenColors.warning : null,
                          ),
                          onPressed: () => _toggleFlag(eq),
                        ),
                      ],
                    ),
                    const SizedBox(height: LumenSpacing.sm),
                    Expanded(
                      child: SingleChildScrollView(
                        child: _QuestionBody(
                          key: ValueKey(eq.id),
                          question: question,
                          answer: answer,
                          onChanged: (response) => _saveResponse(eq, response),
                        ),
                      ),
                    ),
                    const SizedBox(height: LumenSpacing.sm),
                    Row(
                      children: [
                        if (isFree)
                          OutlinedButton(
                            onPressed: _currentIndex == 0 ? null : () => _goToIndex(_currentIndex - 1),
                            child: Text(l10n.flashcardsPrevious),
                          ),
                        const Spacer(),
                        if (!isLast)
                          ElevatedButton(
                            onPressed: () => _goToIndex(_currentIndex + 1),
                            child: Text(l10n.flashcardsNext),
                          )
                        else
                          ElevatedButton(onPressed: _confirmAndSubmit, child: Text(l10n.examSubmitExamButton)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatMarks(double marks) =>
    marks.truncateToDouble() == marks ? marks.toStringAsFixed(0) : marks.toStringAsFixed(1);

/// The blank response for [type], used to flag a question the student has
/// not yet answered (`SaveAnswerUseCase` always needs a response to save).
QuestionResponse blankResponseFor(QuestionType type) => switch (type) {
      QuestionType.singleChoice || QuestionType.multiSelect || QuestionType.trueFalse =>
        const ChoiceResponse({}),
      QuestionType.fillIn => const FillInResponse(''),
      QuestionType.numeric => const NumericResponse(null),
      QuestionType.matching => const MatchingResponse({}),
      QuestionType.essay => const EssayResponse(''),
    };

class _CountdownBadge extends StatelessWidget {
  const _CountdownBadge({required this.remaining});

  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final minutes = remaining.inMinutes;
    final seconds = remaining.inSeconds % 60;
    final text = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    final isLow = remaining <= const Duration(minutes: 2);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.sm, vertical: 6),
      decoration: BoxDecoration(
        color: isLow ? LumenColors.danger.withValues(alpha: 0.1) : LumenColors.background,
        borderRadius: BorderRadius.circular(LumenRadius.sm),
        border: Border.all(color: isLow ? LumenColors.danger : LumenColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, size: 16, color: isLow ? LumenColors.danger : LumenColors.textSecondary),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isLow ? LumenColors.danger : LumenColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionPalette extends StatelessWidget {
  const _QuestionPalette({required this.session, required this.currentIndex, required this.onSelect});

  final AttemptSession session;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: 220,
      color: LumenColors.surface,
      padding: const EdgeInsets.all(LumenSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.examQuestionsHeading, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: LumenSpacing.sm),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: session.questions.length,
              itemBuilder: (context, index) {
                final eq = session.questions[index];
                final answer = session.answers[eq.questionId];
                final answered = answer != null && !answer.response.isBlank;
                final flagged = answer?.isFlagged ?? false;
                final isCurrent = index == currentIndex;
                return InkWell(
                  onTap: () => onSelect(index),
                  borderRadius: BorderRadius.circular(LumenRadius.sm),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? LumenColors.primary
                          : answered
                              ? LumenColors.success.withValues(alpha: 0.12)
                              : LumenColors.background,
                      border: Border.all(
                        color: flagged ? LumenColors.warning : LumenColors.border,
                        width: flagged ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(LumenRadius.sm),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: isCurrent ? LumenColors.onPrimary : LumenColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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

class _QuestionBody extends StatefulWidget {
  const _QuestionBody({super.key, required this.question, required this.answer, required this.onChanged});

  final Question question;
  final Answer? answer;
  final ValueChanged<QuestionResponse> onChanged;

  @override
  State<_QuestionBody> createState() => _QuestionBodyState();
}

class _QuestionBodyState extends State<_QuestionBody> {
  Timer? _debounce;
  TextEditingController? _textController;

  @override
  void initState() {
    super.initState();
    if (widget.question.type == QuestionType.fillIn ||
        widget.question.type == QuestionType.essay ||
        widget.question.type == QuestionType.numeric) {
      _textController = TextEditingController(text: _initialText());
    }
  }

  String _initialText() => switch (widget.answer?.response) {
        FillInResponse(text: final t) => t,
        EssayResponse(text: final t) => t,
        NumericResponse(value: final v) => v?.toString() ?? '',
        _ => '',
      };

  @override
  void dispose() {
    _debounce?.cancel();
    _textController?.dispose();
    super.dispose();
  }

  void _debouncedChange(QuestionResponse response) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => widget.onChanged(response));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.question.stem, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: LumenSpacing.md),
        _buildInput(context),
      ],
    );
  }

  Widget _buildInput(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (widget.question.type) {
      case QuestionType.singleChoice:
      case QuestionType.trueFalse:
        return _choiceInput(multi: false);
      case QuestionType.multiSelect:
        return _choiceInput(multi: true);
      case QuestionType.fillIn:
        return TextField(
          controller: _textController,
          decoration: InputDecoration(hintText: l10n.examFillInHint),
          onChanged: (text) => _debouncedChange(FillInResponse(text)),
        );
      case QuestionType.numeric:
        return TextField(
          controller: _textController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
          decoration: InputDecoration(hintText: l10n.examNumericHint),
          onChanged: (text) => _debouncedChange(NumericResponse(double.tryParse(text.trim()))),
        );
      case QuestionType.matching:
        return _matchingInput();
      case QuestionType.essay:
        return TextField(
          controller: _textController,
          maxLines: 12,
          decoration: InputDecoration(hintText: l10n.examEssayHint),
          onChanged: (text) => _debouncedChange(EssayResponse(text)),
        );
    }
  }

  Widget _choiceInput({required bool multi}) {
    // Rendered in whatever order widget.question.options already carries:
    // LoadAttemptSessionUseCase is responsible for that order (shuffled
    // per student, or authored order when shuffling is off), and must not
    // be silently undone by re-sorting back to the authored order here.
    final options = widget.question.options;
    final current = switch (widget.answer?.response) {
      ChoiceResponse(selectedOptionIds: final ids) => ids,
      _ => const <String>{},
    };
    if (multi) {
      return Column(
        children: [
          for (final option in options)
            CheckboxListTile(
              value: current.contains(option.id),
              title: Text('${option.label}. ${option.text}'),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (checked) {
                final next = {...current};
                if (checked ?? false) {
                  next.add(option.id);
                } else {
                  next.remove(option.id);
                }
                widget.onChanged(ChoiceResponse(next));
              },
            ),
        ],
      );
    }
    return RadioGroup<String>(
      groupValue: current.isEmpty ? null : current.first,
      onChanged: (value) {
        if (value != null) widget.onChanged(ChoiceResponse({value}));
      },
      child: Column(
        children: [
          for (final option in options)
            RadioListTile<String>(value: option.id, title: Text('${option.label}. ${option.text}')),
        ],
      ),
    );
  }

  Widget _matchingInput() {
    final l10n = AppLocalizations.of(context)!;
    final lefts = widget.question.options.where((o) => o.matchGroup == 'left').toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final rights = widget.question.options.where((o) => o.matchGroup == 'right').toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final pairs = switch (widget.answer?.response) {
      MatchingResponse(pairs: final p) => p,
      _ => const <String, String>{},
    };
    return Column(
      children: [
        for (final left in lefts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(child: Text(left.text)),
                const SizedBox(width: LumenSpacing.sm),
                SizedBox(
                  width: 220,
                  child: DropdownButtonFormField<String>(
                    initialValue: pairs[left.id],
                    hint: Text(l10n.examMatchingChooseHint),
                    items: [
                      for (final right in rights)
                        DropdownMenuItem(value: right.id, child: Text(right.text)),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      widget.onChanged(MatchingResponse({...pairs, left.id: value}));
                    },
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
