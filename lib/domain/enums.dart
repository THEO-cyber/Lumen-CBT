/// Shared enums for the domain layer. Kept framework-free (no Flutter, no
/// drift) so they can be imported from presentation, application and
/// infrastructure alike without pulling in persistence concerns.
library;

enum UserRole { superAdmin, teacher, student }

enum AccountStatus { active, locked, disabled }

enum QuestionType {
  singleChoice,
  multiSelect,
  trueFalse,
  fillIn,
  numeric,
  matching,
  essay,
}

enum Difficulty { easy, medium, hard }

/// FR-EX-11: an exam's lifecycle. A published exam (scheduled/open/closed/
/// archived) freezes its question snapshot; only Draft/PendingApproval allow
/// editing questions directly.
enum ExamStatus {
  draft,
  pendingApproval,
  scheduled,
  open,
  closed,
  archived,
}

enum NavigationMode { free, forwardOnly }

/// FR-EX-09: when a student may see their score and corrections.
enum ReleasePolicy { immediateWithCorrections, scoreOnly, teacherReleases }

/// Section 7.2: the attempt state machine.
enum AttemptStatus {
  inProgress,
  submitted,
  autoSubmitted,
  adminSubmitted,
  graded,
  partiallyGraded,
  released,
}

enum SubmitType { manual, auto, admin }

enum ResultSource { cbt, upload, manual }

enum ImportKind { students, questions, results }
