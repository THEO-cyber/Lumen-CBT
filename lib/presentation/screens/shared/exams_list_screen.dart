import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/screens/shared/empty_state.dart';
import 'package:lumen/presentation/screens/shared/exam_create_screen.dart';
import 'package:lumen/presentation/screens/shared/exam_detail_screen.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// FR-EX-05: lists exams for the subjects the caller may see. A
/// SuperAdmin passes null and sees every subject's exams; a teacher
/// passes their own subject ids (via `subjectIdsForTeacher`).
class ExamsListScreen extends ConsumerStatefulWidget {
  const ExamsListScreen({this.allowedSubjectIds, super.key});

  final Set<String>? allowedSubjectIds;

  @override
  ConsumerState<ExamsListScreen> createState() => _ExamsListScreenState();
}

class _ExamsListScreenState extends ConsumerState<ExamsListScreen> {
  List<Exam> _exams = [];
  Map<String, Subject> _subjectsById = {};
  Map<String, SchoolClass> _classesById = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final subjects = await ref.read(academicRepositoryProvider).listSubjects();
    final classes = await ref.read(academicRepositoryProvider).listClasses();
    final allowed = widget.allowedSubjectIds;
    final subjectIds = (allowed ?? subjects.map((s) => s.id).toSet());
    final exams = subjectIds.isEmpty
        ? <Exam>[]
        : await ref.read(examRepositoryProvider).listForSubjects(subjectIds);
    exams.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (!mounted) return;
    setState(() {
      _exams = exams;
      _subjectsById = {for (final s in subjects) s.id: s};
      _classesById = {for (final c in classes) c.id: c};
      _loading = false;
    });
  }

  Future<void> _createExam() async {
    final examId = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (context) => ExamCreateScreen(allowedSubjectIds: widget.allowedSubjectIds),
      ),
    );
    if (examId != null && mounted) {
      await _reload();
      await _openDetail(examId);
    }
  }

  Future<void> _openDetail(String examId) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (context) => ExamDetailScreen(examId: examId)),
    );
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(LumenSpacing.lg, LumenSpacing.md, LumenSpacing.lg, 0),
          child: Row(
            children: [
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _createExam,
                icon: const Icon(Icons.add),
                label: Text(l10n.examsListNewExamButton),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _exams.isEmpty
                  ? EmptyState(icon: Icons.assignment_outlined, message: l10n.examsListEmpty)
                  : ListView.separated(
                      padding: const EdgeInsets.all(LumenSpacing.lg),
                      itemCount: _exams.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (context, index) {
                        final exam = _exams[index];
                        final subjectName = _subjectsById[exam.subjectId]?.name ?? l10n.examsListUnknownSubject;
                        final className = _classesById[exam.classId]?.name ?? l10n.examsListUnknownClass;
                        return ListTile(
                          title: Text(exam.title),
                          subtitle:
                              Text(l10n.examsListSubtitle(subjectName, className, exam.numberOfQuestions)),
                          trailing: Chip(
                            label: Text(examStatusLabel(l10n, exam.status)),
                            backgroundColor: examStatusColor(exam.status).withValues(alpha: 0.12),
                            labelStyle: TextStyle(color: examStatusColor(exam.status)),
                            side: BorderSide.none,
                          ),
                          onTap: () => _openDetail(exam.id),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

/// Shared with [ExamDetailScreen] and [ExamCreateScreen] so a status always
/// reads and colors the same way everywhere it is shown.
String examStatusLabel(AppLocalizations l10n, ExamStatus status) => switch (status) {
      ExamStatus.draft => l10n.examStatusDraft,
      ExamStatus.pendingApproval => l10n.examStatusPendingApproval,
      ExamStatus.scheduled => l10n.examStatusScheduled,
      ExamStatus.open => l10n.examStatusOpen,
      ExamStatus.closed => l10n.examStatusClosed,
      ExamStatus.archived => l10n.examStatusArchived,
    };

Color examStatusColor(ExamStatus status) => switch (status) {
      ExamStatus.draft || ExamStatus.pendingApproval => LumenColors.textSecondary,
      ExamStatus.scheduled => LumenColors.primary,
      ExamStatus.open => LumenColors.success,
      ExamStatus.closed || ExamStatus.archived => LumenColors.warning,
    };
