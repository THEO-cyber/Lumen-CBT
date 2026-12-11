import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/providers/session_controller.dart';

/// Resolves the signed-in teacher's assigned subject ids
/// (`subjectIdsForTeacher`) once, then hands them to [builder] - shared by
/// every teacher-scoped route so that lookup is not duplicated per screen.
class TeacherScopedSubjects extends ConsumerWidget {
  const TeacherScopedSubjects({required this.builder, super.key});

  final Widget Function(BuildContext context, Set<String> subjectIds) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session is! StaffSession) return const SizedBox.shrink();
    return FutureBuilder<Set<String>>(
      future: ref.read(academicRepositoryProvider).subjectIdsForTeacher(session.user.id),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        return builder(context, snapshot.data!);
      },
    );
  }
}
