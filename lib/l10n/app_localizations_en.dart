// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Lumen';

  @override
  String get splashTagline => 'LEARN · PRACTICE · EXCEL';

  @override
  String get splashContinueButton => 'Continue';

  @override
  String get splashPoweredBy => 'Powered by Empire Tech';

  @override
  String get commonDashboard => 'Dashboard';

  @override
  String get roleAdministrator => 'Administrator';

  @override
  String get roleTeacher => 'Teacher';

  @override
  String get roleStudent => 'Student';

  @override
  String get commonRequired => 'Required';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonClose => 'Close';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonBack => 'Back';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String commonWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get commonLogOut => 'Log out';

  @override
  String get commonChangePassword => 'Change password';

  @override
  String get commonBrowseForFile => 'Browse for file...';

  @override
  String get commonFilePickError =>
      'Could not read that file. Make sure it is a valid CSV file.';

  @override
  String get commonOk => 'OK';

  @override
  String get setupTitle => 'Set up Lumen';

  @override
  String get setupSubtitle =>
      'This runs once, on first launch, to create your school profile and administrator account.';

  @override
  String get setupSchoolSectionTitle => 'School';

  @override
  String get setupSchoolNameLabel => 'School name';

  @override
  String get setupMottoLabel => 'Motto (optional)';

  @override
  String get setupGradingScaleLabel => 'Grading scale';

  @override
  String get setupGradeScaleGce => 'GCE (A to U)';

  @override
  String get setupGradeScaleFr => 'Francophone (0 to 20)';

  @override
  String get setupLanguageLabel => 'Language';

  @override
  String get setupAdminSectionTitle => 'Administrator account';

  @override
  String get setupFullNameLabel => 'Full name';

  @override
  String get setupUsernameLabel => 'Username';

  @override
  String get setupPasswordLabel => 'Password';

  @override
  String get setupConfirmPasswordLabel => 'Confirm password';

  @override
  String get setupPasswordTooShort => 'At least 8 characters';

  @override
  String get setupPasswordMismatch => 'Passwords do not match';

  @override
  String get setupSubmitButton => 'Create account and continue';

  @override
  String get loginStudentSubtitle => 'Enter your exam number to begin';

  @override
  String get loginStaffSubtitle => 'Staff sign in';

  @override
  String get loginExamNumberLabel => 'Exam number';

  @override
  String get loginSubmitButton => 'Sign in';

  @override
  String get loginAdminButton => 'Login as admin';

  @override
  String get loginBackButton => 'Back to exam number login';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordForcedTitle => 'Set a new password';

  @override
  String get changePasswordForcedSubtitle =>
      'This is a temporary password. Choose a new one before continuing.';

  @override
  String get changePasswordCurrentLabel => 'Current password';

  @override
  String get changePasswordNewLabel => 'New password';

  @override
  String get changePasswordHint =>
      'At least 8 characters, with a letter and a digit';

  @override
  String get changePasswordConfirmLabel => 'Confirm new password';

  @override
  String get changePasswordMismatchError => 'Passwords do not match';

  @override
  String get changePasswordSubmitButton => 'Change password';

  @override
  String get changePasswordSuccessSnackbar => 'Password changed';

  @override
  String get adminHomeTitle => 'Lumen - Administrator';

  @override
  String get adminFallbackName => 'Administrator';

  @override
  String get adminCardAcademicTitle => 'Academic setup';

  @override
  String get adminCardAcademicSubtitle =>
      'Sessions, classes, subjects and topics';

  @override
  String get adminCardStudentsTitle => 'Students';

  @override
  String get adminCardStudentsSubtitle =>
      'Create logins, manage classes, reset PINs';

  @override
  String get adminCardTeachersTitle => 'Teachers';

  @override
  String get adminCardTeachersSubtitle => 'Create accounts, assign subjects';

  @override
  String get adminCardQuestionsTitle => 'Question bank';

  @override
  String get adminCardQuestionsSubtitle =>
      'Author and edit questions for every subject';

  @override
  String get adminCardExamsTitle => 'Exams';

  @override
  String get adminCardExamsSubtitle =>
      'Create, publish, monitor and release results';

  @override
  String get adminCardResultsUploadTitle => 'Upload results';

  @override
  String get adminCardResultsUploadSubtitle =>
      'Bulk-record marks from paper exams or practicals';

  @override
  String get adminCardAuditLogTitle => 'Audit log';

  @override
  String get adminCardAuditLogSubtitle =>
      'Every sensitive action, with reasons';

  @override
  String get adminCardStatisticsTitle => 'Statistics';

  @override
  String get adminCardStatisticsSubtitle =>
      'Results and performance across the school';

  @override
  String get teacherHomeTitle => 'Lumen - Teacher';

  @override
  String get teacherFallbackName => 'Teacher';

  @override
  String get teacherNoSubjectsAssigned =>
      'No subjects have been assigned to you yet. Ask your administrator to assign one.';

  @override
  String get teacherCardQuestionsTitle => 'Question bank';

  @override
  String get teacherCardQuestionsSubtitle =>
      'Author and edit questions for your subjects';

  @override
  String get teacherCardExamsTitle => 'Exams';

  @override
  String get teacherCardExamsSubtitle =>
      'Create, publish, monitor and mark your exams';

  @override
  String get teacherCardStatisticsTitle => 'Statistics';

  @override
  String get teacherCardStatisticsSubtitle =>
      'Results and performance across your subjects';

  @override
  String get statisticsPageTitle => 'Statistics';

  @override
  String get statisticsOverviewSection => 'Overview';

  @override
  String get statKpiStudents => 'Students';

  @override
  String get statKpiTeachers => 'Teachers';

  @override
  String get statKpiClasses => 'Classes';

  @override
  String get statKpiExams => 'Exams';

  @override
  String get statKpiAveragePercentage => 'Average score';

  @override
  String get statKpiPassRate => 'Pass rate';

  @override
  String get statisticsClassPerformanceSection => 'Performance by class';

  @override
  String get statisticsSubjectPerformanceSection => 'Performance by subject';

  @override
  String get statisticsScoreDistributionSection => 'Score distribution';

  @override
  String get statisticsTopPerformersSection => 'Top performers';

  @override
  String statisticsStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String get statisticsNoData => 'Not enough results have been recorded yet.';

  @override
  String get statisticsViewAllButton => 'View full statistics';

  @override
  String get studentHomeTitle => 'Lumen - Student';

  @override
  String get studentFlashcardsTitle => 'Study flashcards';

  @override
  String get studentFlashcardsSubtitle =>
      'Practice at your own pace - not scored or recorded.';

  @override
  String get studentFlashcardsButton => 'Open flashcards';

  @override
  String get studentHallOfFameTitle => 'Hall of Fame';

  @override
  String get studentHallOfFameSubtitle =>
      'See how your class ranks by average released score.';

  @override
  String get studentHallOfFameButton => 'View Hall of Fame';

  @override
  String gamificationLevelLine(int level, String levelTitle) {
    return 'Level $level - $levelTitle';
  }

  @override
  String gamificationXp(int xp) {
    return '$xp XP';
  }

  @override
  String gamificationProgressLine(int current, int total) {
    return '$current / $total XP to next level';
  }

  @override
  String gamificationStreak(int streak) {
    return '$streak exam win streak';
  }

  @override
  String get badgeFirstExamLabel => 'First Exam';

  @override
  String get badgeFirstExamDescription => 'Completed your first exam';

  @override
  String get badgeOnARollLabel => 'On a Roll';

  @override
  String get badgeOnARollDescription => 'Passed 3 exams in a row';

  @override
  String get badgeUnstoppableLabel => 'Unstoppable';

  @override
  String get badgeUnstoppableDescription => 'Passed 7 exams in a row';

  @override
  String get badgeHighAchieverLabel => 'High Achiever';

  @override
  String get badgeHighAchieverDescription => 'Scored 90% or more on an exam';

  @override
  String get badgePerfectScoreLabel => 'Perfect Score';

  @override
  String get badgePerfectScoreDescription => 'Scored a perfect 100%';

  @override
  String get badgeHonorRollLabel => 'Honor Roll';

  @override
  String get badgeHonorRollDescription => 'Averaging 80% or higher overall';

  @override
  String destResumeExam(String examTitle) {
    return 'Resume: $examTitle';
  }

  @override
  String destReadyToStart(String examTitle) {
    return 'Ready to start: $examTitle';
  }

  @override
  String destDurationMinutes(int minutes) {
    return 'Duration: $minutes minutes.';
  }

  @override
  String get destResumeExamButton => 'Resume exam';

  @override
  String get destEnterExamButton => 'Enter exam';

  @override
  String get destResultPendingTitle => 'Your result is being prepared';

  @override
  String get destResultPendingSubtitle =>
      'Check back once your teacher releases it.';

  @override
  String destResultAvailable(String grade, String percentage) {
    return 'Result available: $grade ($percentage%)';
  }

  @override
  String get destPass => 'Pass';

  @override
  String get destNotPass => 'Not a pass';

  @override
  String get destViewResultButton => 'View result';

  @override
  String get destNoExamTitle => 'No exam available right now';

  @override
  String get destNoExamSubtitle => 'Check back later.';

  @override
  String get hallOfFameEmpty =>
      'No one in your class has a released result yet.';

  @override
  String hallOfFameResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get flashcardsTitle => 'Flashcards';

  @override
  String get flashcardsSetupTitle => 'Study flashcards';

  @override
  String get flashcardsSetupSubtitle =>
      'Review questions from the bank at your own pace. This is just for practice - nothing here is scored or recorded.';

  @override
  String get flashcardsSubjectLabel => 'Subject';

  @override
  String get flashcardsTopicLabel => 'Topic (optional)';

  @override
  String get flashcardsAnyTopic => 'Any topic';

  @override
  String get flashcardsDifficultyLabel => 'Difficulty (optional)';

  @override
  String get flashcardsAnyDifficulty => 'Any difficulty';

  @override
  String get flashcardsStartButton => 'Start studying';

  @override
  String get flashcardsNoneFound =>
      'No questions match that filter yet. Try a different topic or difficulty.';

  @override
  String flashcardsCardOf(int current, int total) {
    return 'Card $current of $total';
  }

  @override
  String get flashcardsEndSession => 'End session';

  @override
  String get flashcardsPrevious => 'Previous';

  @override
  String get flashcardsNext => 'Next';

  @override
  String get flashcardsShowAnswer => 'Show answer';

  @override
  String get flashcardsHideAnswer => 'Hide answer';

  @override
  String get flashcardsShuffle => 'Shuffle deck';

  @override
  String get flashcardsTapToReveal => 'Tap this card to reveal the answer';

  @override
  String get flashcardsAnswerLabel => 'Answer';

  @override
  String get flashcardsAnswerNotSpecified => 'Not specified';

  @override
  String get flashcardsEssayWithNotes =>
      'Open-ended - see the model notes below.';

  @override
  String get flashcardsEssayNoNotes =>
      'Open-ended - compare your answer with your class notes.';

  @override
  String get resultWord => 'Result';

  @override
  String get resultCorrectionsHeading => 'Corrections';

  @override
  String get resultBackToHome => 'Back to home';

  @override
  String resultGradeLabel(String grade) {
    return 'Grade: $grade';
  }

  @override
  String resultTimeUsed(String duration) {
    return 'Time used: $duration';
  }

  @override
  String resultDurationFormat(int minutes, int seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String get resultLeftBlank => '(left blank)';

  @override
  String get resultNoMatchChosen => '(no match chosen)';

  @override
  String resultCorrectAnswerInline(String answer) {
    return 'correct: $answer';
  }

  @override
  String resultYourAnswer(String answer) {
    return 'Your answer: $answer';
  }

  @override
  String resultCorrectAnswer(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String get examExitDialogTitle => 'Exit the exam?';

  @override
  String get examExitDialogContent =>
      'Your exam is still in progress and has not been submitted. Closing now will not submit your answers, but they are saved - you can resume by logging in again before the deadline. Close anyway?';

  @override
  String get examStay => 'Stay';

  @override
  String get examTimeUpTitle => 'Time\'s up';

  @override
  String get examTimeUpContent =>
      'Your exam was submitted automatically because the time allowed for it ended.';

  @override
  String get examSubmitDialogTitle => 'Submit exam?';

  @override
  String examSubmitDialogContent(int answered, int total) {
    return 'You have answered $answered of $total questions. Once submitted you cannot change your answers.';
  }

  @override
  String get examSubmitConfirmButton => 'Submit';

  @override
  String examQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String examMarksLabel(String marks) {
    return '$marks marks';
  }

  @override
  String get examUnflagTooltip => 'Unflag question';

  @override
  String get examFlagTooltip => 'Flag for review';

  @override
  String get examSubmitExamButton => 'Submit exam';

  @override
  String get examQuestionsHeading => 'Questions';

  @override
  String get examFillInHint => 'Type your answer';

  @override
  String get examNumericHint => 'Enter a number';

  @override
  String get examEssayHint => 'Write your answer';

  @override
  String get examMatchingChooseHint => 'Choose a match';

  @override
  String get examStartHeaderSubtitle => 'Review your details before you begin';

  @override
  String get examStartStudentInfoTitle => 'Student';

  @override
  String get examStartNameLabel => 'Name';

  @override
  String get examStartExamNumberLabel => 'Exam number';

  @override
  String get examStartClassLabel => 'Class';

  @override
  String get examStartExamInfoTitle => 'Exam details';

  @override
  String get examStartSubjectLabel => 'Subject';

  @override
  String get examStartDurationLabel => 'Duration';

  @override
  String examStartDurationValue(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get examStartQuestionsLabel => 'Questions';

  @override
  String get examStartTotalMarksLabel => 'Total marks';

  @override
  String get examStartPassMarkLabel => 'Pass mark';

  @override
  String examStartNegativeMarkingNote(String marks) {
    return '$marks marks deducted for each wrong answer';
  }

  @override
  String get examStartInstructionsTitle => 'Instructions';

  @override
  String get examStartWarningTitle => 'Before you begin';

  @override
  String get examStartWarningBody =>
      'Once you start, the exam fills your screen and stays locked until you submit or the timer runs out. Make sure you are ready and will not be disturbed.';

  @override
  String get examStartBeginButton => 'Start exam';

  @override
  String get examStartResumeButton => 'Resume exam';

  @override
  String examStartResumeBanner(String remaining) {
    return 'You already started this exam - $remaining left.';
  }

  @override
  String get examStartBackButton => 'Back to dashboard';

  @override
  String get calculatorTooltip => 'Calculator';

  @override
  String get calculatorTitle => 'Calculator';

  @override
  String get calculatorCloseButton => 'Close';

  @override
  String get examsListTitle => 'Exams';

  @override
  String get examsListNewExamButton => 'New exam';

  @override
  String get examsListEmpty => 'No exams yet';

  @override
  String get examsListUnknownSubject => 'Unknown subject';

  @override
  String get examsListUnknownClass => 'Unknown class';

  @override
  String examsListSubtitle(String subject, String className, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$subject - $className - $_temp0';
  }

  @override
  String get examStatusDraft => 'Draft';

  @override
  String get examStatusPendingApproval => 'Pending approval';

  @override
  String get examStatusScheduled => 'Scheduled';

  @override
  String get examStatusOpen => 'Open';

  @override
  String get examStatusClosed => 'Closed';

  @override
  String get examStatusArchived => 'Archived';

  @override
  String get questionTypeSingleChoice => 'Single choice';

  @override
  String get questionTypeMultiSelect => 'Multiple select';

  @override
  String get questionTypeTrueFalse => 'True / False';

  @override
  String get questionTypeFillIn => 'Fill in the blank';

  @override
  String get questionTypeNumeric => 'Numeric';

  @override
  String get questionTypeMatching => 'Matching';

  @override
  String get questionTypeEssay => 'Essay';

  @override
  String get releasePolicyImmediateWithCorrections =>
      'Immediate, with corrections';

  @override
  String get releasePolicyScoreOnly => 'Immediate, score only';

  @override
  String get releasePolicyTeacherReleases => 'Teacher releases';

  @override
  String questionBankImportedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions imported',
      one: '1 question imported',
    );
    return '$_temp0';
  }

  @override
  String get questionBankTitle => 'Question bank';

  @override
  String get questionBankBulkImportButton => 'Bulk import (CSV)';

  @override
  String get questionBankNewQuestionButton => 'New question';

  @override
  String get questionBankNoSubjects => 'No subjects available yet.';

  @override
  String get questionBankNoQuestions => 'No questions in this subject yet';

  @override
  String questionBankItemSubtitle(
    String type,
    String difficulty,
    String marks,
  ) {
    return '$type - $difficulty - $marks marks';
  }

  @override
  String get questionBankImportDialogTitle => 'Bulk import questions (CSV)';

  @override
  String get questionBankImportDialogHint =>
      'One row per question; every type can be mixed in the same file. Only type, stem and marks are required - leave the columns a type doesn\'t need blank.';

  @override
  String get questionBankCopyHeaderTooltip => 'Copy header to clipboard';

  @override
  String get questionBankCsvContentLabel => 'CSV content';

  @override
  String get questionBankImportButton => 'Import';

  @override
  String get questionEditorTrueOption => 'True';

  @override
  String get questionEditorFalseOption => 'False';

  @override
  String get questionEditorNewTitle => 'New question';

  @override
  String get questionEditorEditTitle => 'Edit question';

  @override
  String get questionEditorTypeLabel => 'Question type';

  @override
  String questionEditorTypeValue(String type) {
    return 'Type: $type';
  }

  @override
  String get questionEditorStemLabel => 'Question stem';

  @override
  String get questionEditorMarksLabel => 'Marks';

  @override
  String get questionEditorTopicLabel => 'Topic (optional)';

  @override
  String get questionEditorTopicNone => 'None';

  @override
  String get questionEditorExplanationLabel =>
      'Explanation shown in corrections (optional)';

  @override
  String get questionEditorSaveButton => 'Save question';

  @override
  String get questionEditorOptionsHeading => 'Options';

  @override
  String get questionEditorOptionTextHint => 'Option text';

  @override
  String get questionEditorAddOption => 'Add option';

  @override
  String get questionEditorAcceptedAnswersHeading => 'Accepted answers';

  @override
  String get questionEditorAcceptedAnswersHint =>
      'Matched case-insensitively, whitespace trimmed';

  @override
  String get questionEditorAcceptedAnswerHint => 'Accepted answer';

  @override
  String get questionEditorAddAcceptedAnswer => 'Add accepted answer';

  @override
  String get questionEditorCorrectValueLabel => 'Correct value';

  @override
  String get questionEditorToleranceLabel => 'Tolerance (+/-)';

  @override
  String get questionEditorMatchingPairsHeading => 'Matching pairs';

  @override
  String get questionEditorMatchingPairsHint =>
      'Each row is one correct pair; the right column is shuffled for the student';

  @override
  String get questionEditorLeftItemHint => 'Left item';

  @override
  String get questionEditorRightItemHint => 'Matching right item';

  @override
  String get questionEditorAddPair => 'Add pair';

  @override
  String get questionEditorRubricLabel =>
      'Marking rubric shown to the teacher (optional)';

  @override
  String get examCreateTitleRequiredError => 'Title is required';

  @override
  String get examCreateSubjectClassError => 'Choose a subject and a class';

  @override
  String get examCreateNoQuestionSelectedError =>
      'Select at least one question';

  @override
  String get examCreateAppBarTitle => 'New exam';

  @override
  String get examCreateTitleLabel => 'Exam title';

  @override
  String get examOverviewSubject => 'Subject';

  @override
  String get examOverviewClass => 'Class';

  @override
  String get examCreateDurationLabel => 'Duration (minutes)';

  @override
  String get examOverviewPassMark => 'Pass mark';

  @override
  String examCreateOpensLabel(String dateTime) {
    return 'Opens: $dateTime';
  }

  @override
  String examCreateClosesLabel(String dateTime) {
    return 'Closes: $dateTime';
  }

  @override
  String get examOverviewNavigation => 'Navigation';

  @override
  String get examCreateFreeNavigation => 'Free navigation';

  @override
  String get examCreateForwardOnly => 'Forward only';

  @override
  String get examCreateResultReleaseLabel => 'Result release';

  @override
  String get examCreateShuffleQuestionsLabel =>
      'Shuffle question order per student';

  @override
  String get examCreateShuffleOptionsLabel =>
      'Shuffle answer-option order per student';

  @override
  String get examCreateShuffleOptionsHint =>
      'Recommended: stops neighbours from comparing answer letters';

  @override
  String examCreateQuestionsHeading(int count) {
    return 'Questions ($count selected)';
  }

  @override
  String get examCreateNoQuestions =>
      'No questions in this subject yet - add some in the question bank first.';

  @override
  String examCreateQuestionSubtitle(String type, String marks) {
    return '$type - $marks marks';
  }

  @override
  String get examCreateSubmitButton => 'Create exam (draft)';

  @override
  String get examWord => 'Exam';

  @override
  String get examDetailNotFound => 'Exam not found';

  @override
  String get examDetailPublishedSnackbar => 'Exam published';

  @override
  String get examDetailReasonLabel => 'Reason (required, for the audit log)';

  @override
  String get examDetailForceSubmitPrompt => 'Force-submit this attempt?';

  @override
  String get examDetailGrantTimePrompt => 'Grant 10 extra minutes?';

  @override
  String get examDetailReopenPrompt => 'Reopen this attempt?';

  @override
  String get examDetailAwardMarksTitle => 'Award marks';

  @override
  String examDetailMarksOutOfLabel(String max) {
    return 'Marks (out of $max)';
  }

  @override
  String get attemptStatusInProgress => 'In progress';

  @override
  String get attemptStatusSubmitted => 'Submitted';

  @override
  String get attemptStatusAutoSubmitted => 'Auto-submitted';

  @override
  String get attemptStatusAdminSubmitted => 'Force-submitted';

  @override
  String get attemptStatusGraded => 'Graded';

  @override
  String get attemptStatusPartiallyGraded => 'Awaiting marking';

  @override
  String get attemptStatusReleased => 'Released';

  @override
  String get examTabOverview => 'Overview';

  @override
  String get examTabStudents => 'Students';

  @override
  String get examTabMonitor => 'Monitor';

  @override
  String get examTabMarking => 'Marking';

  @override
  String get examTabResults => 'Results';

  @override
  String get examTabItemAnalysis => 'Item analysis';

  @override
  String get examOverviewStatus => 'Status';

  @override
  String get examOverviewDuration => 'Duration';

  @override
  String examDurationMinutesValue(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get examOverviewWindowOpens => 'Window opens';

  @override
  String get examOverviewWindowCloses => 'Window closes';

  @override
  String get examOverviewTotalMarks => 'Total marks';

  @override
  String get examOverviewQuestions => 'Questions';

  @override
  String get examOverviewFree => 'Free';

  @override
  String get examOverviewForwardOnly => 'Forward only';

  @override
  String get examOverviewReleasePolicy => 'Release policy';

  @override
  String get examOverviewShuffleQuestions => 'Shuffle questions';

  @override
  String get examOverviewShuffleOptions => 'Shuffle options';

  @override
  String get examDetailPublishButton => 'Publish exam';

  @override
  String get examDetailPublishedNotice =>
      'This exam is published; its questions and window are frozen.';

  @override
  String examDetailAssignedCount(int count) {
    return '$count assigned';
  }

  @override
  String get examDetailAssignStudentsButton => 'Assign students';

  @override
  String get examDetailNoStudentsAssigned => 'No students assigned yet';

  @override
  String get examDetailGenerateCodesButton => 'Generate login codes';

  @override
  String get examDetailGenerateCodesTitle => 'Generate new login codes?';

  @override
  String examDetailGenerateCodesContent(int count) {
    return 'Generate a fresh exam number for all $count assigned student(s)? Their previous numbers will stop working.';
  }

  @override
  String get examDetailGenerateCodesConfirmButton => 'Generate';

  @override
  String examDetailCodesGeneratedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count login codes generated',
      one: '1 login code generated',
    );
    return '$_temp0';
  }

  @override
  String get examDetailNotStarted => 'Not started';

  @override
  String examDetailFocusLossSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' - $count focus losses',
      one: ' - 1 focus loss',
    );
    return '$_temp0';
  }

  @override
  String get examDetailPlus10MinButton => '+10 min';

  @override
  String get examDetailForceSubmitButton => 'Force-submit';

  @override
  String get examDetailReopenButton => 'Reopen';

  @override
  String get examDetailNoEssaysPending => 'No essays awaiting marking';

  @override
  String get examDetailQuestionTextUnavailable => '(question text unavailable)';

  @override
  String get examDetailBlankAnswer => '(blank)';

  @override
  String get examDetailMarkButton => 'Mark';

  @override
  String get examDetailAutoReleaseNotice =>
      'This exam releases results automatically; there is nothing to approve here.';

  @override
  String get examDetailNoGradedResults => 'No graded results yet';

  @override
  String get examDetailPrintResultSlipsButton => 'Print result slips';

  @override
  String examDetailResultsScoreLine(
    String score,
    String maxScore,
    String grade,
  ) {
    return '$score/$maxScore - $grade';
  }

  @override
  String get examDetailReleaseButton => 'Release';

  @override
  String get examDetailItemAnalysisUnavailable =>
      'Item analysis is available once this exam is published';

  @override
  String get examDetailNoGradedAttempts => 'No graded attempts yet';

  @override
  String examDetailItemAnalysisIntro(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count graded attempts',
      one: '1 graded attempt',
    );
    return 'Based on $_temp0. Difficulty is the average share of marks earned on each question (higher means easier). Discrimination compares the top and bottom 27% of students by overall score on each question: 0.3+ is a well-behaved item, below 0.2 (or negative) is worth reviewing.';
  }

  @override
  String get examDetailItemAnalysisTooFew =>
      ' Too few graded attempts yet to compute it.';

  @override
  String get examDetailColumnNumber => '#';

  @override
  String get examDetailColumnQuestion => 'Question';

  @override
  String get examDetailColumnType => 'Type';

  @override
  String get examDetailColumnMarks => 'Marks';

  @override
  String get examDetailColumnAnswered => 'Answered';

  @override
  String get examDetailColumnDifficulty => 'Difficulty';

  @override
  String get examDetailColumnDiscrimination => 'Discrimination';

  @override
  String get examDetailEveryoneAssigned =>
      'Every student in this class is already assigned';

  @override
  String get examDetailAssignButton => 'Assign';

  @override
  String get resultsUploadTitle => 'Upload results';

  @override
  String get resultsUploadIntro =>
      'For marks from a paper exam, practical or any assessment not taken on a computer. Each row becomes a result tied to the student\'s exam number, visible alongside their CBT results.';

  @override
  String get resultsUploadAssessmentTitleLabel => 'Assessment title';

  @override
  String get resultsUploadMaxScoreLabel => 'Max score';

  @override
  String get resultsUploadMaxScoreError => 'Max score must be a number';

  @override
  String get resultsUploadPassMarkLabel => 'Pass mark (optional)';

  @override
  String get resultsUploadPassMarkHint => 'Defaults to 50% of max score';

  @override
  String resultsUploadImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results imported',
      one: '1 result imported',
    );
    return '$_temp0';
  }

  @override
  String get academicSetupTitle => 'Academic setup';

  @override
  String get academicSetupTabSessions => 'Sessions';

  @override
  String get academicSetupTabClasses => 'Classes';

  @override
  String get academicSetupTabSubjects => 'Subjects';

  @override
  String get academicSetupTabTopics => 'Topics';

  @override
  String get academicSetupNewSessionLabel => 'New session, e.g. 2026/2027';

  @override
  String get academicSetupAddSessionButton => 'Add session';

  @override
  String get academicSetupActiveChip => 'Active';

  @override
  String get academicSetupCreateSessionFirstError =>
      'Create an academic session first';

  @override
  String get academicSetupSessionLabel => 'Session';

  @override
  String get academicSetupClassNameLabel => 'Class name, e.g. Form 4A';

  @override
  String get academicSetupLevelLabel => 'Level, e.g. Form 4';

  @override
  String get academicSetupAddClassButton => 'Add class';

  @override
  String get academicSetupSubjectNameLabel => 'Subject name, e.g. Mathematics';

  @override
  String get academicSetupSubjectCodeLabel => 'Code, e.g. MATH';

  @override
  String get academicSetupAddSubjectButton => 'Add subject';

  @override
  String get academicSetupCreateSubjectFirstError => 'Create a subject first';

  @override
  String get academicSetupTopicNameLabel => 'Topic name';

  @override
  String get academicSetupAddTopicButton => 'Add topic';

  @override
  String get studentsScreenCreateClassFirst =>
      'Create a class first (Academic setup)';

  @override
  String studentsScreenLoginsCreatedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count logins created',
      one: '1 login created',
    );
    return '$_temp0';
  }

  @override
  String get studentsScreenWriteDownWarning =>
      'Write these down or print them now - each exam number stops working once a new one is generated.';

  @override
  String get studentsScreenColumnName => 'Name';

  @override
  String get studentsScreenColumnExamNumber => 'Exam number';

  @override
  String get studentsScreenPrintSlipsButton => 'Print slips';

  @override
  String get studentsScreenDoneButton => 'Done';

  @override
  String get studentsScreenGenerateClassCodesButton =>
      'Generate codes for class';

  @override
  String get studentsScreenGenerateClassCodesTitle =>
      'Generate new codes for the whole class?';

  @override
  String studentsScreenGenerateClassCodesContent(int count) {
    return 'Generate a fresh exam number for all $count student(s) in this class? Their previous numbers will stop working.';
  }

  @override
  String get studentsScreenRegenerateCodeTitle => 'Generate a new login code?';

  @override
  String studentsScreenRegenerateCodeContent(String name) {
    return 'Generate a new exam number for $name? The old number will stop working.';
  }

  @override
  String get studentsScreenRegenerateButton => 'New code';

  @override
  String studentsScreenNewCodeTitle(String name) {
    return 'New login code for $name';
  }

  @override
  String get studentsScreenTitle => 'Students';

  @override
  String get studentsScreenAddStudentsButton => 'Add students';

  @override
  String get studentsScreenChooseClassHint => 'Choose a class';

  @override
  String get studentsScreenNoStudents => 'No students in this class yet';

  @override
  String get studentsDialogTypeOneNameError =>
      'Type at least one name, one per line';

  @override
  String get studentsDialogTitle => 'Add students';

  @override
  String get studentsDialogTypeNamesTab => 'Type names';

  @override
  String get studentsDialogPasteCsvTab => 'Paste CSV';

  @override
  String get studentsDialogOneNamePerLine => 'One full name per line';

  @override
  String get studentsDialogCsvHeaderHint =>
      'Header row required: fullName,className (gender and matricule optional)';

  @override
  String get studentsDialogGenerateButton => 'Generate';

  @override
  String teachersScreenAccountCreatedTitle(String name) {
    return 'Teacher account for $name';
  }

  @override
  String get teachersScreenWriteDownWarning =>
      'Write this down or print it now - the password cannot be shown again.';

  @override
  String teachersScreenUsernameLine(String username) {
    return 'Username: $username';
  }

  @override
  String get teachersScreenTitle => 'Teachers';

  @override
  String get teachersScreenAddTeacherButton => 'Add teacher';

  @override
  String get teachersScreenNoTeachers => 'No teachers yet';

  @override
  String teachersScreenNoSubjectsSubtitle(String username) {
    return '$username - no subjects assigned';
  }

  @override
  String teachersScreenSubjectsSubtitle(String username, String subjects) {
    return '$username - $subjects';
  }

  @override
  String get teachersScreenAssignSubjectButton => 'Assign subject';

  @override
  String get teachersScreenCreateButton => 'Create';

  @override
  String get auditLogTitle => 'Audit log';

  @override
  String get auditLogEmpty => 'No sensitive actions recorded yet';

  @override
  String auditLogActorLine(String actor, String entity, String entityId) {
    return '$actor - $entity $entityId';
  }

  @override
  String auditLogReasonLine(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get aboutNavTitle => 'About';

  @override
  String aboutVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get aboutWhatIsLumenTitle => 'What is Lumen?';

  @override
  String get aboutWhatIsLumenBody =>
      'Lumen is an offline-first computer-based testing (CBT) system built for Cameroonian schools. It runs entirely on the school\'s own computers with no internet connection required: SuperAdmins and Teachers set up classes, subjects and question banks, Teachers author and schedule timed exams, and students sit them on a lab of networked machines using only an exam number issued fresh for each sitting. Answers are auto-saved and auto-submitted when time runs out, essays are marked by hand, and results, item analysis and school-wide statistics are available the moment grading is done.';

  @override
  String get aboutInstallationTitle => 'This installation';

  @override
  String get aboutInstallationUnavailable =>
      'No school profile has been set up yet.';

  @override
  String get aboutDeveloperTitle => 'Developed by';
}
