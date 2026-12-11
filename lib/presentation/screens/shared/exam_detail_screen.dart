import 'package:flutter/material.dart' hide NavigationMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import 'package:lumen/application/exams/analyze_exam_items_use_case.dart';
import 'package:lumen/application/exams/load_exam_attempts_overview_use_case.dart';
import 'package:lumen/application/students/regenerate_exam_login_codes_use_case.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/empty_state.dart';
import 'package:lumen/presentation/screens/shared/exams_list_screen.dart' show examStatusLabel;
import 'package:lumen/presentation/screens/shared/label_helpers.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// FR-EX/FR-SA/FR-RS: one exam's full lifecycle after creation - publish
/// it, assign students, monitor attempts in progress, mark essays and
/// release results. Everything here is scoped to one exam, so its state
/// (exam, assignments, attempt overviews, question stems) is loaded once
/// and shared across tabs, rather than each tab re-querying it.
class ExamDetailScreen extends ConsumerStatefulWidget {
  const ExamDetailScreen({required this.examId, super.key});

  final String examId;

  @override
  ConsumerState<ExamDetailScreen> createState() => _ExamDetailScreenState();
}

class _ExamDetailScreenState extends ConsumerState<ExamDetailScreen> {
  Exam? _exam;
  Subject? _subject;
  SchoolClass? _schoolClass;
  Map<String, String> _questionStems = {};
  Map<String, double> _questionMaxMarks = {};
  List<StudentAccount> _classStudents = [];
  Set<String> _assignedIds = {};
  List<ExamAttemptOverview> _overviews = [];
  ExamItemAnalysis? _itemAnalysis;
  bool _loading = true;
  String? _error;

  String get _actorId {
    final session = ref.read(sessionProvider);
    return session is StaffSession ? session.user.id : 'unknown';
  }

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final exam = await ref.read(examRepositoryProvider).findById(widget.examId);
    if (exam == null) {
      if (!mounted) return;
      // Left null rather than resolved here: `build()` already falls back
      // to the localized "not found" string below, and resolving it here
      // would mean looking up `AppLocalizations.of(context)` from inside
      // initState()'s call stack, before this element has finished
      // mounting - an inherited-widget lookup Flutter's own framework
      // assertion (debug/test builds only; stripped in release) rejects.
      setState(() {
        _error = null;
        _loading = false;
      });
      return;
    }
    final subject = await ref.read(academicRepositoryProvider).findSubjectById(exam.subjectId);
    final schoolClass = await ref.read(academicRepositoryProvider).findClassById(exam.classId);
    final examQuestions = await ref.read(examRepositoryProvider).listExamQuestions(exam.id);
    final classStudents = await ref.read(studentRepositoryProvider).listByClass(exam.classId);
    final assignedIds = (await ref.read(examRepositoryProvider).listAssignedStudentIds(exam.id)).toSet();

    final stems = <String, String>{};
    final maxMarks = <String, double>{};
    final missingQuestionIds = <String>[];
    for (final eq in examQuestions) {
      if (eq.snapshot != null) {
        stems[eq.questionId] = eq.snapshot!.stem;
        maxMarks[eq.questionId] = eq.marksFor(eq.snapshot!);
      } else {
        missingQuestionIds.add(eq.questionId);
      }
    }
    if (missingQuestionIds.isNotEmpty) {
      final liveQuestions = await ref.read(questionRepositoryProvider).findByIds(missingQuestionIds);
      final liveById = {for (final q in liveQuestions) q.id: q};
      for (final eq in examQuestions) {
        final live = liveById[eq.questionId];
        if (live != null) {
          stems[eq.questionId] = live.stem;
          maxMarks[eq.questionId] = eq.marksFor(live);
        }
      }
    }

    final overviewsResult = await ref.read(loadExamAttemptsOverviewUseCaseProvider).call(examId: exam.id);
    ExamItemAnalysis? itemAnalysis;
    if (exam.status != ExamStatus.draft && exam.status != ExamStatus.pendingApproval) {
      final analysisResult = await ref.read(analyzeExamItemsUseCaseProvider).call(examId: exam.id);
      itemAnalysis = analysisResult.valueOrNull;
    }

    if (!mounted) return;
    setState(() {
      _exam = exam;
      _subject = subject;
      _schoolClass = schoolClass;
      _questionStems = stems;
      _questionMaxMarks = maxMarks;
      _classStudents = classStudents;
      _assignedIds = assignedIds;
      _overviews = overviewsResult.valueOrNull ?? [];
      _itemAnalysis = itemAnalysis;
      _loading = false;
      _error = overviewsResult.isErr ? overviewsResult.failureOrNull!.message : null;
    });
  }

  Future<void> _publish() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await ref.read(publishExamUseCaseProvider).call(examId: widget.examId);
    if (!mounted) return;
    if (result.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      return;
    }
    await _reload();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.examDetailPublishedSnackbar)));
  }

  Future<void> _assignStudents() async {
    final unassigned = _classStudents.where((s) => !_assignedIds.contains(s.user.id)).toList();
    final chosen = await showDialog<Set<String>>(
      context: context,
      builder: (context) => _AssignStudentsDialog(students: unassigned),
    );
    if (chosen == null || chosen.isEmpty) return;
    final result = await ref
        .read(assignStudentsToExamUseCaseProvider)
        .call(examId: widget.examId, studentIds: chosen.toList());
    if (!mounted) return;
    if (result.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      return;
    }
    await _reload();
  }

  Future<void> _generateLoginCodes() async {
    final l10n = AppLocalizations.of(context)!;
    if (_overviews.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.examDetailGenerateCodesTitle),
        content: Text(l10n.examDetailGenerateCodesContent(_overviews.length)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.examDetailGenerateCodesConfirmButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final result = await ref.read(regenerateExamLoginCodesUseCaseProvider).call(
          studentIds: _overviews.map((o) => o.student.user.id).toList(),
        );
    if (!mounted) return;
    if (result.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      return;
    }
    await _reload();
    if (!mounted) return;
    await _showGeneratedCodes(result.valueOrNull!);
  }

  Future<void> _showGeneratedCodes(List<RegeneratedLogin> logins) {
    final l10n = AppLocalizations.of(context)!;
    final exam = _exam!;
    final className = _schoolClass?.name ?? exam.classId;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.examDetailCodesGeneratedTitle(logins.length)),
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
                      for (final login in logins)
                        DataRow(cells: [
                          DataCell(Text(login.account.user.fullName)),
                          DataCell(Text(login.account.profile.examNumber)),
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
            onPressed: () async {
              final bytes = await ref.read(buildLoginSlipsPdfUseCaseProvider).call(
                    students: logins.map((l) => l.account).toList(),
                    className: className,
                    contextLabel: exam.title,
                  );
              await Printing.layoutPdf(onLayout: (format) async => bytes);
            },
            icon: const Icon(Icons.print_outlined),
            label: Text(l10n.studentsScreenPrintSlipsButton),
          ),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.studentsScreenDoneButton)),
        ],
      ),
    );
  }

  Future<String?> _promptReason(String title) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 2,
          decoration: InputDecoration(labelText: l10n.examDetailReasonLabel),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );
  }

  Future<void> _forceSubmit(Attempt attempt) async {
    final l10n = AppLocalizations.of(context)!;
    final reason = await _promptReason(l10n.examDetailForceSubmitPrompt);
    if (reason == null || reason.isEmpty || !mounted) return;
    final result = await ref
        .read(forceSubmitAttemptUseCaseProvider)
        .call(attemptId: attempt.id, actorId: _actorId, reason: reason);
    if (!mounted) return;
    if (result.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      return;
    }
    await _reload();
  }

  Future<void> _grantExtraTime(Attempt attempt) async {
    final l10n = AppLocalizations.of(context)!;
    final reason = await _promptReason(l10n.examDetailGrantTimePrompt);
    if (reason == null || reason.isEmpty || !mounted) return;
    final result = await ref
        .read(grantExtraTimeUseCaseProvider)
        .call(attemptId: attempt.id, extraSeconds: 600, actorId: _actorId, reason: reason);
    if (!mounted) return;
    if (result.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      return;
    }
    await _reload();
  }

  Future<void> _reopen(Attempt attempt) async {
    final l10n = AppLocalizations.of(context)!;
    final reason = await _promptReason(l10n.examDetailReopenPrompt);
    if (reason == null || reason.isEmpty || !mounted) return;
    final result = await ref
        .read(reopenAttemptUseCaseProvider)
        .call(attemptId: attempt.id, actorId: _actorId, reason: reason);
    if (!mounted) return;
    if (result.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      return;
    }
    await _reload();
  }

  Future<void> _markEssay(Attempt attempt, Answer answer, double maxMarks) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final marks = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.examDetailAwardMarksTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.examDetailMarksOutOfLabel(maxMarks.toString())),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(double.tryParse(controller.text.trim())),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (marks == null || !mounted) return;
    final result = await ref.read(markEssayAnswerUseCaseProvider).call(
          attemptId: attempt.id,
          questionId: answer.questionId,
          marksAwarded: marks,
          actorId: _actorId,
        );
    if (!mounted) return;
    if (result.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      return;
    }
    await _reload();
  }

  Future<void> _releaseResult(Attempt attempt) async {
    final result = await ref.read(releaseResultUseCaseProvider).call(attemptId: attempt.id, actorId: _actorId);
    if (!mounted) return;
    if (result.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.failureOrNull!.message)));
      return;
    }
    await _reload();
  }

  String _attemptStatusLabel(AppLocalizations l10n, AttemptStatus status) => switch (status) {
        AttemptStatus.inProgress => l10n.attemptStatusInProgress,
        AttemptStatus.submitted => l10n.attemptStatusSubmitted,
        AttemptStatus.autoSubmitted => l10n.attemptStatusAutoSubmitted,
        AttemptStatus.adminSubmitted => l10n.attemptStatusAdminSubmitted,
        AttemptStatus.graded => l10n.attemptStatusGraded,
        AttemptStatus.partiallyGraded => l10n.attemptStatusPartiallyGraded,
        AttemptStatus.released => l10n.attemptStatusReleased,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final exam = _exam;
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (exam == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.examWord)),
        body: Center(child: Text(_error ?? l10n.examDetailNotFound)),
      );
    }

    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: Text(exam.title),
          bottom: TabBar(tabs: [
            Tab(text: l10n.examTabOverview),
            Tab(text: l10n.examTabStudents),
            Tab(text: l10n.examTabMonitor),
            Tab(text: l10n.examTabMarking),
            Tab(text: l10n.examTabResults),
            Tab(text: l10n.examTabItemAnalysis),
          ]),
        ),
        body: TabBarView(
          children: [
            _buildOverviewTab(exam),
            _buildStudentsTab(),
            _buildMonitorTab(),
            _buildMarkingTab(),
            _buildResultsTab(exam),
            _buildItemAnalysisTab(exam),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(Exam exam) {
    final l10n = AppLocalizations.of(context)!;
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: LumenSpacing.xs / 2),
          child: Row(
            children: [
              SizedBox(width: 180, child: Text(label, style: const TextStyle(color: LumenColors.textSecondary))),
              Expanded(child: Text(value)),
            ],
          ),
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(LumenSpacing.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            row(l10n.examOverviewSubject, _subject?.name ?? exam.subjectId),
            row(l10n.examOverviewClass, _schoolClass?.name ?? exam.classId),
            row(l10n.examOverviewStatus, examStatusLabel(l10n, exam.status)),
            row(l10n.examOverviewDuration, l10n.examDurationMinutesValue(exam.durationMin)),
            row(l10n.examOverviewWindowOpens, exam.windowOpen.toLocal().toString()),
            row(l10n.examOverviewWindowCloses, exam.windowClose.toLocal().toString()),
            row(l10n.examOverviewPassMark, exam.passMark.toString()),
            row(l10n.examOverviewTotalMarks, exam.totalMarks?.toString() ?? '-'),
            row(l10n.examOverviewQuestions, exam.numberOfQuestions.toString()),
            row(
              l10n.examOverviewNavigation,
              exam.navigationMode == NavigationMode.free ? l10n.examOverviewFree : l10n.examOverviewForwardOnly,
            ),
            row(l10n.examOverviewReleasePolicy, releasePolicyLabel(l10n, exam.releasePolicy)),
            row(l10n.examOverviewShuffleQuestions, exam.shuffleQuestions ? l10n.commonYes : l10n.commonNo),
            row(l10n.examOverviewShuffleOptions, exam.shuffleOptions ? l10n.commonYes : l10n.commonNo),
            const SizedBox(height: LumenSpacing.lg),
            if (exam.status == ExamStatus.draft || exam.status == ExamStatus.pendingApproval)
              ElevatedButton.icon(
                onPressed: _publish,
                icon: const Icon(Icons.publish),
                label: Text(l10n.examDetailPublishButton),
              )
            else
              Text(
                l10n.examDetailPublishedNotice,
                style: const TextStyle(color: LumenColors.textSecondary),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentsTab() {
    final l10n = AppLocalizations.of(context)!;
    final assigned = _overviews;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(LumenSpacing.lg),
          child: Row(
            children: [
              Text(l10n.examDetailAssignedCount(assigned.length), style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              if (assigned.isNotEmpty) ...[
                OutlinedButton.icon(
                  onPressed: _generateLoginCodes,
                  icon: const Icon(Icons.qr_code_2_outlined),
                  label: Text(l10n.examDetailGenerateCodesButton),
                ),
                const SizedBox(width: LumenSpacing.sm),
              ],
              ElevatedButton.icon(
                onPressed: _assignStudents,
                icon: const Icon(Icons.person_add),
                label: Text(l10n.examDetailAssignStudentsButton),
              ),
            ],
          ),
        ),
        Expanded(
          child: assigned.isEmpty
              ? EmptyState(icon: Icons.group_add_outlined, message: l10n.examDetailNoStudentsAssigned)
              : ListView.separated(
                  itemCount: assigned.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final overview = assigned[index];
                    return ListTile(
                      title: Text(overview.student.user.fullName),
                      subtitle: Text(overview.student.profile.examNumber),
                      trailing: Text(
                        overview.attempt == null
                            ? l10n.examDetailNotStarted
                            : _attemptStatusLabel(l10n, overview.attempt!.status),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMonitorTab() {
    final l10n = AppLocalizations.of(context)!;
    return _overviews.isEmpty
        ? EmptyState(icon: Icons.group_add_outlined, message: l10n.examDetailNoStudentsAssigned)
        : ListView.separated(
            itemCount: _overviews.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final overview = _overviews[index];
              final attempt = overview.attempt;
              return ListTile(
                title: Text(overview.student.user.fullName),
                subtitle: Text(
                  attempt == null
                      ? l10n.examDetailNotStarted
                      : '${_attemptStatusLabel(l10n, attempt.status)}'
                          '${attempt.focusLossCount > 0 ? l10n.examDetailFocusLossSuffix(attempt.focusLossCount) : ""}',
                ),
                trailing: attempt == null
                    ? null
                    : Wrap(
                        spacing: LumenSpacing.xs,
                        children: [
                          if (attempt.isActive) ...[
                            OutlinedButton(
                              onPressed: () => _grantExtraTime(attempt),
                              child: Text(l10n.examDetailPlus10MinButton),
                            ),
                            OutlinedButton(
                              onPressed: () => _forceSubmit(attempt),
                              child: Text(l10n.examDetailForceSubmitButton),
                            ),
                          ] else if (attempt.reopenCount == 0 &&
                              (attempt.status == AttemptStatus.autoSubmitted ||
                                  attempt.status == AttemptStatus.adminSubmitted))
                            OutlinedButton(
                              onPressed: () => _reopen(attempt),
                              child: Text(l10n.examDetailReopenButton),
                            ),
                        ],
                      ),
              );
            },
          );
  }

  Widget _buildMarkingTab() {
    final l10n = AppLocalizations.of(context)!;
    final pending = _overviews.where((o) => o.hasPendingEssays).toList();
    if (pending.isEmpty) {
      return EmptyState(icon: Icons.task_alt, message: l10n.examDetailNoEssaysPending);
    }
    return ListView(
      padding: const EdgeInsets.all(LumenSpacing.lg),
      children: [
        for (final overview in pending)
          Card(
            margin: const EdgeInsets.only(bottom: LumenSpacing.md),
            child: Padding(
              padding: const EdgeInsets.all(LumenSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(overview.student.user.fullName, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: LumenSpacing.xs),
                  for (final answer in overview.pendingEssays) ...[
                    const Divider(),
                    Text(
                      _questionStems[answer.questionId] ?? l10n.examDetailQuestionTextUnavailable,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: LumenSpacing.xs),
                    Text(
                      (answer.response as EssayResponse).text.isEmpty
                          ? l10n.examDetailBlankAnswer
                          : (answer.response as EssayResponse).text,
                    ),
                    const SizedBox(height: LumenSpacing.sm),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () => _markEssay(
                          overview.attempt!,
                          answer,
                          _questionMaxMarks[answer.questionId] ?? 0,
                        ),
                        child: Text(l10n.examDetailMarkButton),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _printResultSlips(Exam exam) async {
    final subject = _subject;
    final schoolClass = _schoolClass;
    if (subject == null || schoolClass == null) return;
    final bytes = await ref.read(buildResultSlipsPdfUseCaseProvider).call(
          exam: exam,
          subject: subject,
          schoolClass: schoolClass,
          overviews: _overviews,
        );
    await Printing.layoutPdf(onLayout: (format) async => bytes);
  }

  Widget _buildResultsTab(Exam exam) {
    final l10n = AppLocalizations.of(context)!;
    if (exam.releasePolicy != ReleasePolicy.teacherReleases) {
      return EmptyState(icon: Icons.info_outline, message: l10n.examDetailAutoReleaseNotice);
    }
    final withResults = _overviews.where((o) => o.result != null).toList();
    if (withResults.isEmpty) {
      return EmptyState(icon: Icons.grading_outlined, message: l10n.examDetailNoGradedResults);
    }
    final anyReleased = withResults.any((o) => o.result!.isReleased);
    return Column(
      children: [
        if (anyReleased)
          Padding(
            padding: const EdgeInsets.all(LumenSpacing.sm),
            child: Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () => _printResultSlips(exam),
                icon: const Icon(Icons.print_outlined),
                label: Text(l10n.examDetailPrintResultSlipsButton),
              ),
            ),
          ),
        Expanded(
          child: ListView.separated(
            itemCount: withResults.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final overview = withResults[index];
              final result = overview.result!;
              return ListTile(
                title: Text(overview.student.user.fullName),
                subtitle:
                    Text(l10n.examDetailResultsScoreLine(result.score.toString(), result.maxScore.toString(), result.grade)),
                trailing: result.isReleased
                    ? Text(l10n.attemptStatusReleased, style: const TextStyle(color: LumenColors.success))
                    : FilledButton(
                        onPressed: () => _releaseResult(overview.attempt!),
                        child: Text(l10n.examDetailReleaseButton),
                      ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Section convention: a discrimination index of 0.3+ is a well-behaved
  /// item, 0.2-0.29 is marginal, and anything lower (including negative,
  /// where weaker students outscored stronger ones) is worth reviewing.
  Color _discriminationColor(double value) {
    if (value >= 0.3) return LumenColors.success;
    if (value >= 0.2) return LumenColors.warning;
    return LumenColors.danger;
  }

  Widget _buildItemAnalysisTab(Exam exam) {
    final l10n = AppLocalizations.of(context)!;
    final analysis = _itemAnalysis;
    if (exam.status == ExamStatus.draft || exam.status == ExamStatus.pendingApproval) {
      return EmptyState(icon: Icons.insights_outlined, message: l10n.examDetailItemAnalysisUnavailable);
    }
    if (analysis == null || analysis.gradedAttemptCount == 0) {
      return EmptyState(icon: Icons.insights_outlined, message: l10n.examDetailNoGradedAttempts);
    }
    final enoughForDiscrimination = analysis.gradedAttemptCount >= 2;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(LumenSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.examDetailItemAnalysisIntro(analysis.gradedAttemptCount) +
                (enoughForDiscrimination ? '' : l10n.examDetailItemAnalysisTooFew),
            style: const TextStyle(color: LumenColors.textSecondary),
          ),
          const SizedBox(height: LumenSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(l10n.examDetailColumnNumber)),
                DataColumn(label: Text(l10n.examDetailColumnQuestion)),
                DataColumn(label: Text(l10n.examDetailColumnType)),
                DataColumn(label: Text(l10n.examDetailColumnMarks)),
                DataColumn(label: Text(l10n.examDetailColumnAnswered)),
                DataColumn(label: Text(l10n.examDetailColumnDifficulty)),
                DataColumn(label: Text(l10n.examDetailColumnDiscrimination)),
              ],
              rows: [
                for (final item in analysis.items)
                  DataRow(cells: [
                    DataCell(Text('${item.order + 1}')),
                    DataCell(ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Text(item.stem, overflow: TextOverflow.ellipsis),
                    )),
                    DataCell(Text(questionTypeLabel(l10n, item.type))),
                    DataCell(Text(item.maxMarks.toString())),
                    DataCell(Text('${item.respondedCount}')),
                    DataCell(Text(
                      item.difficultyIndex == null
                          ? '-'
                          : '${(item.difficultyIndex! * 100).round()}%',
                    )),
                    DataCell(
                      item.discriminationIndex == null
                          ? const Text('-')
                          : Text(
                              item.discriminationIndex!.toStringAsFixed(2),
                              style: TextStyle(
                                color: _discriminationColor(item.discriminationIndex!),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AssignStudentsDialog extends StatefulWidget {
  const _AssignStudentsDialog({required this.students});

  final List<StudentAccount> students;

  @override
  State<_AssignStudentsDialog> createState() => _AssignStudentsDialogState();
}

class _AssignStudentsDialogState extends State<_AssignStudentsDialog> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.examDetailAssignStudentsButton),
      content: SizedBox(
        width: 420,
        height: 400,
        child: widget.students.isEmpty
            ? EmptyState(icon: Icons.check_circle_outline, message: l10n.examDetailEveryoneAssigned)
            : ListView(
                children: [
                  for (final s in widget.students)
                    CheckboxListTile(
                      value: _selected.contains(s.user.id),
                      title: Text(s.user.fullName),
                      subtitle: Text(s.profile.examNumber),
                      onChanged: (checked) => setState(() {
                        if (checked ?? false) {
                          _selected.add(s.user.id);
                        } else {
                          _selected.remove(s.user.id);
                        }
                      }),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(
          onPressed: _selected.isEmpty ? null : () => Navigator.of(context).pop(_selected),
          child: Text(l10n.examDetailAssignButton),
        ),
      ],
    );
  }
}
