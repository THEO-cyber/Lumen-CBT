import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/core_providers.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/screens/shared/lumen_hero_header.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// Shown before a student is ever let into [ExamTakingScreen]: their own
/// details and the exam's details, so they can confirm "this is me, this
/// is the right exam" before the clock and the screen lockdown begin.
/// Nothing here starts the attempt - that only happens once the student
/// presses Start/Resume (see `ExamTakingScreen._bootstrap`), so reading
/// this page never costs exam time.
class ExamStartScreen extends ConsumerStatefulWidget {
  const ExamStartScreen({required this.examId, super.key});

  final String examId;

  @override
  ConsumerState<ExamStartScreen> createState() => _ExamStartScreenState();
}

class _ExamStartScreenState extends ConsumerState<ExamStartScreen> {
  late Future<_ExamStartData?> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_ExamStartData?> _load() async {
    final session = ref.read(sessionProvider);
    if (session is! StudentSession) return null;

    final exam = await ref.read(examRepositoryProvider).findById(widget.examId);
    if (exam == null) return null;

    final subject = await ref.read(academicRepositoryProvider).findSubjectById(exam.subjectId);
    final schoolClass = await ref.read(academicRepositoryProvider).findClassById(session.account.profile.classId);
    final activeAttempt = await ref
        .read(attemptRepositoryProvider)
        .findActiveForExamAndStudent(widget.examId, session.account.user.id);

    return _ExamStartData(
      exam: exam,
      subject: subject,
      schoolClass: schoolClass,
      studentName: session.account.user.fullName,
      examNumber: session.account.profile.examNumber,
      activeAttempt: activeAttempt,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: const Text('Lumen')),
      body: FutureBuilder<_ExamStartData?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data;
          if (data == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(LumenSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: LumenColors.danger, size: 40),
                    const SizedBox(height: LumenSpacing.sm),
                    Text(l10n.examDetailNotFound, textAlign: TextAlign.center),
                    const SizedBox(height: LumenSpacing.md),
                    ElevatedButton(
                      onPressed: () => context.go('/student'),
                      child: Text(l10n.resultBackToHome),
                    ),
                  ],
                ),
              ),
            );
          }
          return _buildContent(context, l10n, data);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, AppLocalizations l10n, _ExamStartData data) {
    final exam = data.exam;
    final isResuming = data.activeAttempt != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(LumenSpacing.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LumenHeroHeader(
              title: exam.title,
              subtitle: l10n.examStartHeaderSubtitle,
              icon: Icons.assignment_outlined,
            ),
            const SizedBox(height: LumenSpacing.md),
            if (isResuming) ...[
              _resumeBanner(context, l10n, data.activeAttempt!),
              const SizedBox(height: LumenSpacing.md),
            ],
            _section(
              context,
              title: l10n.examStartStudentInfoTitle,
              icon: Icons.person_outline,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow(l10n.examStartNameLabel, data.studentName),
                  _infoRow(l10n.examStartExamNumberLabel, data.examNumber),
                  _infoRow(l10n.examStartClassLabel, data.schoolClass?.name ?? '-'),
                ],
              ),
            ),
            const SizedBox(height: LumenSpacing.md),
            _section(
              context,
              title: l10n.examStartExamInfoTitle,
              icon: Icons.menu_book_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow(l10n.examStartSubjectLabel, data.subject?.name ?? '-'),
                  _infoRow(l10n.examStartDurationLabel, l10n.examStartDurationValue(exam.durationMin)),
                  _infoRow(l10n.examStartQuestionsLabel, '${exam.numberOfQuestions}'),
                  if (exam.totalMarks != null)
                    _infoRow(l10n.examStartTotalMarksLabel, _formatMarks(exam.totalMarks!)),
                  _infoRow(l10n.examStartPassMarkLabel, _formatMarks(exam.passMark)),
                  if (exam.negativeMarkPerWrong != null && exam.negativeMarkPerWrong! > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: LumenSpacing.xs),
                      child: Text(
                        l10n.examStartNegativeMarkingNote(_formatMarks(exam.negativeMarkPerWrong!)),
                        style: const TextStyle(color: LumenColors.warning, fontStyle: FontStyle.italic),
                      ),
                    ),
                  if (exam.instructions != null && exam.instructions!.trim().isNotEmpty) ...[
                    const SizedBox(height: LumenSpacing.sm),
                    Text(l10n.examStartInstructionsTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: LumenSpacing.xs),
                    Text(exam.instructions!, style: const TextStyle(height: 1.5)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: LumenSpacing.md),
            Container(
              padding: const EdgeInsets.all(LumenSpacing.md),
              decoration: BoxDecoration(
                color: LumenColors.warning.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(LumenRadius.md),
                border: Border.all(color: LumenColors.warning.withValues(alpha: 0.4)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: LumenColors.warning),
                  const SizedBox(width: LumenSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.examStartWarningTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(l10n.examStartWarningBody),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: LumenSpacing.lg),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => context.go('/student'),
                  child: Text(l10n.examStartBackButton),
                ),
                const Spacer(),
                FilledButton.icon(
                  icon: Icon(isResuming ? Icons.play_arrow_rounded : Icons.rocket_launch_outlined),
                  onPressed: () => context.go('/student/exam/${widget.examId}/take'),
                  label: Text(isResuming ? l10n.examStartResumeButton : l10n.examStartBeginButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _resumeBanner(BuildContext context, AppLocalizations l10n, Attempt attempt) {
    final remaining = attempt.remainingAt(ref.read(clockProvider).now());
    final minutes = remaining.inMinutes.toString().padLeft(2, '0');
    final seconds = (remaining.inSeconds % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.all(LumenSpacing.sm),
      decoration: BoxDecoration(
        color: LumenColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(LumenRadius.sm),
      ),
      child: Row(
        children: [
          const Icon(Icons.history_rounded, size: 18, color: LumenColors.primary),
          const SizedBox(width: LumenSpacing.xs),
          Expanded(child: Text(l10n.examStartResumeBanner('$minutes:$seconds'))),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            SizedBox(
              width: 140,
              child: Text(label, style: const TextStyle(color: LumenColors.textSecondary)),
            ),
            Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      );

  Widget _section(BuildContext context, {required String title, required IconData icon, required Widget child}) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(LumenSpacing.md),
        decoration: BoxDecoration(
          color: LumenColors.surface,
          borderRadius: BorderRadius.circular(LumenRadius.md),
          border: Border.all(color: LumenColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: LumenColors.primary),
                const SizedBox(width: LumenSpacing.xs),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: LumenSpacing.sm),
            child,
          ],
        ),
      );
}

String _formatMarks(double marks) =>
    marks.truncateToDouble() == marks ? marks.toStringAsFixed(0) : marks.toStringAsFixed(1);

class _ExamStartData {
  const _ExamStartData({
    required this.exam,
    required this.subject,
    required this.schoolClass,
    required this.studentName,
    required this.examNumber,
    required this.activeAttempt,
  });

  final Exam exam;
  final Subject? subject;
  final SchoolClass? schoolClass;
  final String studentName;
  final String examNumber;
  final Attempt? activeAttempt;
}
