import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';

/// Localized labels for domain enums shown in more than one screen
/// (question bank, question editor, exam creation, exam detail), kept in
/// one place so every screen reads a question type, difficulty or release
/// policy the same way.
String questionTypeLabel(AppLocalizations l10n, QuestionType type) => switch (type) {
      QuestionType.singleChoice => l10n.questionTypeSingleChoice,
      QuestionType.multiSelect => l10n.questionTypeMultiSelect,
      QuestionType.trueFalse => l10n.questionTypeTrueFalse,
      QuestionType.fillIn => l10n.questionTypeFillIn,
      QuestionType.numeric => l10n.questionTypeNumeric,
      QuestionType.matching => l10n.questionTypeMatching,
      QuestionType.essay => l10n.questionTypeEssay,
    };

String difficultyLabel(AppLocalizations l10n, Difficulty difficulty) => switch (difficulty) {
      Difficulty.easy => l10n.difficultyEasy,
      Difficulty.medium => l10n.difficultyMedium,
      Difficulty.hard => l10n.difficultyHard,
    };

String releasePolicyLabel(AppLocalizations l10n, ReleasePolicy policy) => switch (policy) {
      ReleasePolicy.immediateWithCorrections => l10n.releasePolicyImmediateWithCorrections,
      ReleasePolicy.scoreOnly => l10n.releasePolicyScoreOnly,
      ReleasePolicy.teacherReleases => l10n.releasePolicyTeacherReleases,
    };
