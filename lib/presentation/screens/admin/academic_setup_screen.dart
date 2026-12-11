import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/core_providers.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// FR-SA-02: manages the academic structure (sessions, classes, subjects,
/// topics) that everything else - students, question bank, exams - is
/// built on top of.
class AcademicSetupScreen extends StatelessWidget {
  const AcademicSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          ColoredBox(
            color: LumenColors.surface,
            child: TabBar(
              labelColor: LumenColors.primary,
              unselectedLabelColor: LumenColors.textSecondary,
              tabs: [
                Tab(text: l10n.academicSetupTabSessions),
                Tab(text: l10n.academicSetupTabClasses),
                Tab(text: l10n.academicSetupTabSubjects),
                Tab(text: l10n.academicSetupTabTopics),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(children: [
              _SessionsTab(),
              _ClassesTab(),
              _SubjectsTab(),
              _TopicsTab(),
            ]),
          ),
        ],
      ),
    );
  }
}

/// Shared "list on the left-ish, add-form at top" shell every tab uses.
class _TabScaffold extends StatelessWidget {
  const _TabScaffold({required this.form, required this.list});

  final Widget form;
  final Widget list;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(LumenSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(child: Padding(padding: const EdgeInsets.all(LumenSpacing.md), child: form)),
          const SizedBox(height: LumenSpacing.md),
          Expanded(child: list),
        ],
      ),
    );
  }
}

class _SessionsTab extends ConsumerStatefulWidget {
  const _SessionsTab();

  @override
  ConsumerState<_SessionsTab> createState() => _SessionsTabState();
}

class _SessionsTabState extends ConsumerState<_SessionsTab> {
  final _nameController = TextEditingController();
  List<AcademicSession> _sessions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final sessions = await ref.read(schoolRepositoryProvider).listSessions();
    if (!mounted) return;
    setState(() {
      _sessions = sessions;
      _loading = false;
    });
  }

  Future<void> _create() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final makeActive = _sessions.isEmpty;
    await ref.read(schoolRepositoryProvider).createSession(AcademicSession(
          id: ref.read(idGeneratorProvider).generate(),
          name: name,
          isActive: makeActive,
          createdAt: ref.read(clockProvider).now(),
        ));
    _nameController.clear();
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _TabScaffold(
      form: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.academicSetupNewSessionLabel),
            ),
          ),
          const SizedBox(width: LumenSpacing.sm),
          ElevatedButton(onPressed: _create, child: Text(l10n.academicSetupAddSessionButton)),
        ],
      ),
      list: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              itemCount: _sessions.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final session = _sessions[index];
                return ListTile(
                  title: Text(session.name),
                  trailing: session.isActive
                      ? Chip(label: Text(l10n.academicSetupActiveChip))
                      : null,
                );
              },
            ),
    );
  }
}

class _ClassesTab extends ConsumerStatefulWidget {
  const _ClassesTab();

  @override
  ConsumerState<_ClassesTab> createState() => _ClassesTabState();
}

class _ClassesTabState extends ConsumerState<_ClassesTab> {
  final _nameController = TextEditingController();
  final _levelController = TextEditingController();
  List<SchoolClass> _classes = [];
  List<AcademicSession> _sessions = [];
  String? _selectedSessionId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _levelController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final classes = await ref.read(academicRepositoryProvider).listClasses();
    final sessions = await ref.read(schoolRepositoryProvider).listSessions();
    if (!mounted) return;
    setState(() {
      _classes = classes;
      _sessions = sessions;
      _selectedSessionId ??= sessions.where((s) => s.isActive).firstOrNull?.id ?? sessions.firstOrNull?.id;
      _loading = false;
    });
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim();
    final level = _levelController.text.trim();
    final sessionId = _selectedSessionId;
    if (sessionId == null) {
      setState(() => _error = l10n.academicSetupCreateSessionFirstError);
      return;
    }
    final result = await ref.read(createClassUseCaseProvider).call(
          schoolClass: SchoolClass(
            id: ref.read(idGeneratorProvider).generate(),
            name: name,
            level: level,
            sessionId: sessionId,
            createdAt: ref.read(clockProvider).now(),
          ),
        );
    if (result.isErr) {
      setState(() => _error = result.failureOrNull!.message);
      return;
    }
    _nameController.clear();
    _levelController.clear();
    setState(() => _error = null);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _TabScaffold(
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedSessionId,
                  decoration: InputDecoration(labelText: l10n.academicSetupSessionLabel),
                  items: [
                    for (final s in _sessions) DropdownMenuItem(value: s.id, child: Text(s.name)),
                  ],
                  onChanged: (value) => setState(() => _selectedSessionId = value),
                ),
              ),
              const SizedBox(width: LumenSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: l10n.academicSetupClassNameLabel),
                ),
              ),
              const SizedBox(width: LumenSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _levelController,
                  decoration: InputDecoration(labelText: l10n.academicSetupLevelLabel),
                ),
              ),
              const SizedBox(width: LumenSpacing.sm),
              ElevatedButton(onPressed: _create, child: Text(l10n.academicSetupAddClassButton)),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: LumenSpacing.xs),
            Text(_error!, style: const TextStyle(color: LumenColors.danger)),
          ],
        ],
      ),
      list: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              itemCount: _classes.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final c = _classes[index];
                final sessionName = _sessions.where((s) => s.id == c.sessionId).firstOrNull?.name ?? '';
                return ListTile(title: Text(c.name), subtitle: Text('${c.level} - $sessionName'));
              },
            ),
    );
  }
}

class _SubjectsTab extends ConsumerStatefulWidget {
  const _SubjectsTab();

  @override
  ConsumerState<_SubjectsTab> createState() => _SubjectsTabState();
}

class _SubjectsTabState extends ConsumerState<_SubjectsTab> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  List<Subject> _subjects = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final subjects = await ref.read(academicRepositoryProvider).listSubjects();
    if (!mounted) return;
    setState(() {
      _subjects = subjects;
      _loading = false;
    });
  }

  Future<void> _create() async {
    final result = await ref.read(createSubjectUseCaseProvider).call(
          subject: Subject(
            id: ref.read(idGeneratorProvider).generate(),
            name: _nameController.text.trim(),
            code: _codeController.text.trim(),
            createdAt: ref.read(clockProvider).now(),
          ),
        );
    if (result.isErr) {
      setState(() => _error = result.failureOrNull!.message);
      return;
    }
    _nameController.clear();
    _codeController.clear();
    setState(() => _error = null);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _TabScaffold(
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: l10n.academicSetupSubjectNameLabel),
                ),
              ),
              const SizedBox(width: LumenSpacing.sm),
              SizedBox(
                width: 140,
                child: TextField(
                  controller: _codeController,
                  decoration: InputDecoration(labelText: l10n.academicSetupSubjectCodeLabel),
                ),
              ),
              const SizedBox(width: LumenSpacing.sm),
              ElevatedButton(onPressed: _create, child: Text(l10n.academicSetupAddSubjectButton)),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: LumenSpacing.xs),
            Text(_error!, style: const TextStyle(color: LumenColors.danger)),
          ],
        ],
      ),
      list: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              itemCount: _subjects.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final s = _subjects[index];
                return ListTile(title: Text(s.name), subtitle: Text(s.code));
              },
            ),
    );
  }
}

class _TopicsTab extends ConsumerStatefulWidget {
  const _TopicsTab();

  @override
  ConsumerState<_TopicsTab> createState() => _TopicsTabState();
}

class _TopicsTabState extends ConsumerState<_TopicsTab> {
  final _nameController = TextEditingController();
  List<Subject> _subjects = [];
  List<Topic> _topics = [];
  String? _selectedSubjectId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final subjects = await ref.read(academicRepositoryProvider).listSubjects();
    _selectedSubjectId ??= subjects.firstOrNull?.id;
    final topics = _selectedSubjectId == null
        ? <Topic>[]
        : await ref.read(academicRepositoryProvider).listTopics(_selectedSubjectId!);
    if (!mounted) return;
    setState(() {
      _subjects = subjects;
      _topics = topics;
      _loading = false;
    });
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context)!;
    final subjectId = _selectedSubjectId;
    if (subjectId == null) {
      setState(() => _error = l10n.academicSetupCreateSubjectFirstError);
      return;
    }
    final result = await ref.read(createTopicUseCaseProvider).call(
          topic: Topic(
            id: ref.read(idGeneratorProvider).generate(),
            subjectId: subjectId,
            name: _nameController.text.trim(),
          ),
        );
    if (result.isErr) {
      setState(() => _error = result.failureOrNull!.message);
      return;
    }
    _nameController.clear();
    setState(() => _error = null);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _TabScaffold(
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedSubjectId,
                  decoration: InputDecoration(labelText: l10n.examOverviewSubject),
                  items: [
                    for (final s in _subjects) DropdownMenuItem(value: s.id, child: Text(s.name)),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedSubjectId = value);
                    _reload();
                  },
                ),
              ),
              const SizedBox(width: LumenSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: l10n.academicSetupTopicNameLabel),
                ),
              ),
              const SizedBox(width: LumenSpacing.sm),
              ElevatedButton(onPressed: _create, child: Text(l10n.academicSetupAddTopicButton)),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: LumenSpacing.xs),
            Text(_error!, style: const TextStyle(color: LumenColors.danger)),
          ],
        ],
      ),
      list: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              itemCount: _topics.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) => ListTile(title: Text(_topics[index].name)),
            ),
    );
  }
}
