import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Application title, shown in the OS window title bar
  ///
  /// In en, this message translates to:
  /// **'Lumen'**
  String get appTitle;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'LEARN · PRACTICE · EXCEL'**
  String get splashTagline;

  /// No description provided for @splashContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get splashContinueButton;

  /// No description provided for @splashPoweredBy.
  ///
  /// In en, this message translates to:
  /// **'Powered by Empire Tech'**
  String get splashPoweredBy;

  /// No description provided for @commonDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get commonDashboard;

  /// No description provided for @roleAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get roleAdministrator;

  /// No description provided for @roleTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get roleTeacher;

  /// No description provided for @roleStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get roleStudent;

  /// No description provided for @commonRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonRequired;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String commonWelcome(String name);

  /// No description provided for @commonLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get commonLogOut;

  /// No description provided for @commonChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get commonChangePassword;

  /// No description provided for @commonBrowseForFile.
  ///
  /// In en, this message translates to:
  /// **'Browse for file...'**
  String get commonBrowseForFile;

  /// No description provided for @commonFilePickError.
  ///
  /// In en, this message translates to:
  /// **'Could not read that file. Make sure it is a valid CSV file.'**
  String get commonFilePickError;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up Lumen'**
  String get setupTitle;

  /// No description provided for @setupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This runs once, on first launch, to create your school profile and administrator account.'**
  String get setupSubtitle;

  /// No description provided for @setupSchoolSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get setupSchoolSectionTitle;

  /// No description provided for @setupSchoolNameLabel.
  ///
  /// In en, this message translates to:
  /// **'School name'**
  String get setupSchoolNameLabel;

  /// No description provided for @setupMottoLabel.
  ///
  /// In en, this message translates to:
  /// **'Motto (optional)'**
  String get setupMottoLabel;

  /// No description provided for @setupGradingScaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Grading scale'**
  String get setupGradingScaleLabel;

  /// No description provided for @setupGradeScaleGce.
  ///
  /// In en, this message translates to:
  /// **'GCE (A to U)'**
  String get setupGradeScaleGce;

  /// No description provided for @setupGradeScaleFr.
  ///
  /// In en, this message translates to:
  /// **'Francophone (0 to 20)'**
  String get setupGradeScaleFr;

  /// No description provided for @setupLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get setupLanguageLabel;

  /// No description provided for @setupAdminSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Administrator account'**
  String get setupAdminSectionTitle;

  /// No description provided for @setupFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get setupFullNameLabel;

  /// No description provided for @setupUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get setupUsernameLabel;

  /// No description provided for @setupPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get setupPasswordLabel;

  /// No description provided for @setupConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get setupConfirmPasswordLabel;

  /// No description provided for @setupPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get setupPasswordTooShort;

  /// No description provided for @setupPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get setupPasswordMismatch;

  /// No description provided for @setupSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Create account and continue'**
  String get setupSubmitButton;

  /// No description provided for @loginStudentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your exam number to begin'**
  String get loginStudentSubtitle;

  /// No description provided for @loginStaffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Staff sign in'**
  String get loginStaffSubtitle;

  /// No description provided for @loginExamNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Exam number'**
  String get loginExamNumberLabel;

  /// No description provided for @loginSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmitButton;

  /// No description provided for @loginAdminButton.
  ///
  /// In en, this message translates to:
  /// **'Login as admin'**
  String get loginAdminButton;

  /// No description provided for @loginBackButton.
  ///
  /// In en, this message translates to:
  /// **'Back to exam number login'**
  String get loginBackButton;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordForcedTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get changePasswordForcedTitle;

  /// No description provided for @changePasswordForcedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is a temporary password. Choose a new one before continuing.'**
  String get changePasswordForcedSubtitle;

  /// No description provided for @changePasswordCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get changePasswordCurrentLabel;

  /// No description provided for @changePasswordNewLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get changePasswordNewLabel;

  /// No description provided for @changePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters, with a letter and a digit'**
  String get changePasswordHint;

  /// No description provided for @changePasswordConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get changePasswordConfirmLabel;

  /// No description provided for @changePasswordMismatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get changePasswordMismatchError;

  /// No description provided for @changePasswordSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordSubmitButton;

  /// No description provided for @changePasswordSuccessSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get changePasswordSuccessSnackbar;

  /// No description provided for @adminHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Lumen - Administrator'**
  String get adminHomeTitle;

  /// No description provided for @adminFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get adminFallbackName;

  /// No description provided for @adminCardAcademicTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic setup'**
  String get adminCardAcademicTitle;

  /// No description provided for @adminCardAcademicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sessions, classes, subjects and topics'**
  String get adminCardAcademicSubtitle;

  /// No description provided for @adminCardStudentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get adminCardStudentsTitle;

  /// No description provided for @adminCardStudentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create logins, manage classes, reset PINs'**
  String get adminCardStudentsSubtitle;

  /// No description provided for @adminCardTeachersTitle.
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get adminCardTeachersTitle;

  /// No description provided for @adminCardTeachersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create accounts, assign subjects'**
  String get adminCardTeachersSubtitle;

  /// No description provided for @adminCardQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Question bank'**
  String get adminCardQuestionsTitle;

  /// No description provided for @adminCardQuestionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Author and edit questions for every subject'**
  String get adminCardQuestionsSubtitle;

  /// No description provided for @adminCardExamsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get adminCardExamsTitle;

  /// No description provided for @adminCardExamsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create, publish, monitor and release results'**
  String get adminCardExamsSubtitle;

  /// No description provided for @adminCardResultsUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload results'**
  String get adminCardResultsUploadTitle;

  /// No description provided for @adminCardResultsUploadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bulk-record marks from paper exams or practicals'**
  String get adminCardResultsUploadSubtitle;

  /// No description provided for @adminCardAuditLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get adminCardAuditLogTitle;

  /// No description provided for @adminCardAuditLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every sensitive action, with reasons'**
  String get adminCardAuditLogSubtitle;

  /// No description provided for @adminCardStatisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get adminCardStatisticsTitle;

  /// No description provided for @adminCardStatisticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Results and performance across the school'**
  String get adminCardStatisticsSubtitle;

  /// No description provided for @teacherHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Lumen - Teacher'**
  String get teacherHomeTitle;

  /// No description provided for @teacherFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get teacherFallbackName;

  /// No description provided for @teacherNoSubjectsAssigned.
  ///
  /// In en, this message translates to:
  /// **'No subjects have been assigned to you yet. Ask your administrator to assign one.'**
  String get teacherNoSubjectsAssigned;

  /// No description provided for @teacherCardQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Question bank'**
  String get teacherCardQuestionsTitle;

  /// No description provided for @teacherCardQuestionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Author and edit questions for your subjects'**
  String get teacherCardQuestionsSubtitle;

  /// No description provided for @teacherCardExamsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get teacherCardExamsTitle;

  /// No description provided for @teacherCardExamsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create, publish, monitor and mark your exams'**
  String get teacherCardExamsSubtitle;

  /// No description provided for @teacherCardStatisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get teacherCardStatisticsTitle;

  /// No description provided for @teacherCardStatisticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Results and performance across your subjects'**
  String get teacherCardStatisticsSubtitle;

  /// No description provided for @statisticsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statisticsPageTitle;

  /// No description provided for @statisticsOverviewSection.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get statisticsOverviewSection;

  /// No description provided for @statKpiStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get statKpiStudents;

  /// No description provided for @statKpiTeachers.
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get statKpiTeachers;

  /// No description provided for @statKpiClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get statKpiClasses;

  /// No description provided for @statKpiExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get statKpiExams;

  /// No description provided for @statKpiAveragePercentage.
  ///
  /// In en, this message translates to:
  /// **'Average score'**
  String get statKpiAveragePercentage;

  /// No description provided for @statKpiPassRate.
  ///
  /// In en, this message translates to:
  /// **'Pass rate'**
  String get statKpiPassRate;

  /// No description provided for @statisticsClassPerformanceSection.
  ///
  /// In en, this message translates to:
  /// **'Performance by class'**
  String get statisticsClassPerformanceSection;

  /// No description provided for @statisticsSubjectPerformanceSection.
  ///
  /// In en, this message translates to:
  /// **'Performance by subject'**
  String get statisticsSubjectPerformanceSection;

  /// No description provided for @statisticsScoreDistributionSection.
  ///
  /// In en, this message translates to:
  /// **'Score distribution'**
  String get statisticsScoreDistributionSection;

  /// No description provided for @statisticsTopPerformersSection.
  ///
  /// In en, this message translates to:
  /// **'Top performers'**
  String get statisticsTopPerformersSection;

  /// No description provided for @statisticsStudentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 student} other{{count} students}}'**
  String statisticsStudentCount(int count);

  /// No description provided for @statisticsNoData.
  ///
  /// In en, this message translates to:
  /// **'Not enough results have been recorded yet.'**
  String get statisticsNoData;

  /// No description provided for @statisticsViewAllButton.
  ///
  /// In en, this message translates to:
  /// **'View full statistics'**
  String get statisticsViewAllButton;

  /// No description provided for @studentHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Lumen - Student'**
  String get studentHomeTitle;

  /// No description provided for @studentFlashcardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Study flashcards'**
  String get studentFlashcardsTitle;

  /// No description provided for @studentFlashcardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Practice at your own pace - not scored or recorded.'**
  String get studentFlashcardsSubtitle;

  /// No description provided for @studentFlashcardsButton.
  ///
  /// In en, this message translates to:
  /// **'Open flashcards'**
  String get studentFlashcardsButton;

  /// No description provided for @studentHallOfFameTitle.
  ///
  /// In en, this message translates to:
  /// **'Hall of Fame'**
  String get studentHallOfFameTitle;

  /// No description provided for @studentHallOfFameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See how your class ranks by average released score.'**
  String get studentHallOfFameSubtitle;

  /// No description provided for @studentHallOfFameButton.
  ///
  /// In en, this message translates to:
  /// **'View Hall of Fame'**
  String get studentHallOfFameButton;

  /// No description provided for @gamificationLevelLine.
  ///
  /// In en, this message translates to:
  /// **'Level {level} - {levelTitle}'**
  String gamificationLevelLine(int level, String levelTitle);

  /// No description provided for @gamificationXp.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String gamificationXp(int xp);

  /// No description provided for @gamificationProgressLine.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total} XP to next level'**
  String gamificationProgressLine(int current, int total);

  /// No description provided for @gamificationStreak.
  ///
  /// In en, this message translates to:
  /// **'{streak} exam win streak'**
  String gamificationStreak(int streak);

  /// No description provided for @badgeFirstExamLabel.
  ///
  /// In en, this message translates to:
  /// **'First Exam'**
  String get badgeFirstExamLabel;

  /// No description provided for @badgeFirstExamDescription.
  ///
  /// In en, this message translates to:
  /// **'Completed your first exam'**
  String get badgeFirstExamDescription;

  /// No description provided for @badgeOnARollLabel.
  ///
  /// In en, this message translates to:
  /// **'On a Roll'**
  String get badgeOnARollLabel;

  /// No description provided for @badgeOnARollDescription.
  ///
  /// In en, this message translates to:
  /// **'Passed 3 exams in a row'**
  String get badgeOnARollDescription;

  /// No description provided for @badgeUnstoppableLabel.
  ///
  /// In en, this message translates to:
  /// **'Unstoppable'**
  String get badgeUnstoppableLabel;

  /// No description provided for @badgeUnstoppableDescription.
  ///
  /// In en, this message translates to:
  /// **'Passed 7 exams in a row'**
  String get badgeUnstoppableDescription;

  /// No description provided for @badgeHighAchieverLabel.
  ///
  /// In en, this message translates to:
  /// **'High Achiever'**
  String get badgeHighAchieverLabel;

  /// No description provided for @badgeHighAchieverDescription.
  ///
  /// In en, this message translates to:
  /// **'Scored 90% or more on an exam'**
  String get badgeHighAchieverDescription;

  /// No description provided for @badgePerfectScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Perfect Score'**
  String get badgePerfectScoreLabel;

  /// No description provided for @badgePerfectScoreDescription.
  ///
  /// In en, this message translates to:
  /// **'Scored a perfect 100%'**
  String get badgePerfectScoreDescription;

  /// No description provided for @badgeHonorRollLabel.
  ///
  /// In en, this message translates to:
  /// **'Honor Roll'**
  String get badgeHonorRollLabel;

  /// No description provided for @badgeHonorRollDescription.
  ///
  /// In en, this message translates to:
  /// **'Averaging 80% or higher overall'**
  String get badgeHonorRollDescription;

  /// No description provided for @destResumeExam.
  ///
  /// In en, this message translates to:
  /// **'Resume: {examTitle}'**
  String destResumeExam(String examTitle);

  /// No description provided for @destReadyToStart.
  ///
  /// In en, this message translates to:
  /// **'Ready to start: {examTitle}'**
  String destReadyToStart(String examTitle);

  /// No description provided for @destDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'Duration: {minutes} minutes.'**
  String destDurationMinutes(int minutes);

  /// No description provided for @destResumeExamButton.
  ///
  /// In en, this message translates to:
  /// **'Resume exam'**
  String get destResumeExamButton;

  /// No description provided for @destEnterExamButton.
  ///
  /// In en, this message translates to:
  /// **'Enter exam'**
  String get destEnterExamButton;

  /// No description provided for @destResultPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your result is being prepared'**
  String get destResultPendingTitle;

  /// No description provided for @destResultPendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check back once your teacher releases it.'**
  String get destResultPendingSubtitle;

  /// No description provided for @destResultAvailable.
  ///
  /// In en, this message translates to:
  /// **'Result available: {grade} ({percentage}%)'**
  String destResultAvailable(String grade, String percentage);

  /// No description provided for @destPass.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get destPass;

  /// No description provided for @destNotPass.
  ///
  /// In en, this message translates to:
  /// **'Not a pass'**
  String get destNotPass;

  /// No description provided for @destViewResultButton.
  ///
  /// In en, this message translates to:
  /// **'View result'**
  String get destViewResultButton;

  /// No description provided for @destNoExamTitle.
  ///
  /// In en, this message translates to:
  /// **'No exam available right now'**
  String get destNoExamTitle;

  /// No description provided for @destNoExamSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check back later.'**
  String get destNoExamSubtitle;

  /// No description provided for @hallOfFameEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one in your class has a released result yet.'**
  String get hallOfFameEmpty;

  /// No description provided for @hallOfFameResultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String hallOfFameResultCount(int count);

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @flashcardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get flashcardsTitle;

  /// No description provided for @flashcardsSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Study flashcards'**
  String get flashcardsSetupTitle;

  /// No description provided for @flashcardsSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review questions from the bank at your own pace. This is just for practice - nothing here is scored or recorded.'**
  String get flashcardsSetupSubtitle;

  /// No description provided for @flashcardsSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get flashcardsSubjectLabel;

  /// No description provided for @flashcardsTopicLabel.
  ///
  /// In en, this message translates to:
  /// **'Topic (optional)'**
  String get flashcardsTopicLabel;

  /// No description provided for @flashcardsAnyTopic.
  ///
  /// In en, this message translates to:
  /// **'Any topic'**
  String get flashcardsAnyTopic;

  /// No description provided for @flashcardsDifficultyLabel.
  ///
  /// In en, this message translates to:
  /// **'Difficulty (optional)'**
  String get flashcardsDifficultyLabel;

  /// No description provided for @flashcardsAnyDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Any difficulty'**
  String get flashcardsAnyDifficulty;

  /// No description provided for @flashcardsStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start studying'**
  String get flashcardsStartButton;

  /// No description provided for @flashcardsNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No questions match that filter yet. Try a different topic or difficulty.'**
  String get flashcardsNoneFound;

  /// No description provided for @flashcardsCardOf.
  ///
  /// In en, this message translates to:
  /// **'Card {current} of {total}'**
  String flashcardsCardOf(int current, int total);

  /// No description provided for @flashcardsEndSession.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get flashcardsEndSession;

  /// No description provided for @flashcardsPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get flashcardsPrevious;

  /// No description provided for @flashcardsNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get flashcardsNext;

  /// No description provided for @flashcardsShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get flashcardsShowAnswer;

  /// No description provided for @flashcardsHideAnswer.
  ///
  /// In en, this message translates to:
  /// **'Hide answer'**
  String get flashcardsHideAnswer;

  /// No description provided for @flashcardsShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle deck'**
  String get flashcardsShuffle;

  /// No description provided for @flashcardsTapToReveal.
  ///
  /// In en, this message translates to:
  /// **'Tap this card to reveal the answer'**
  String get flashcardsTapToReveal;

  /// No description provided for @flashcardsAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get flashcardsAnswerLabel;

  /// No description provided for @flashcardsAnswerNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get flashcardsAnswerNotSpecified;

  /// No description provided for @flashcardsEssayWithNotes.
  ///
  /// In en, this message translates to:
  /// **'Open-ended - see the model notes below.'**
  String get flashcardsEssayWithNotes;

  /// No description provided for @flashcardsEssayNoNotes.
  ///
  /// In en, this message translates to:
  /// **'Open-ended - compare your answer with your class notes.'**
  String get flashcardsEssayNoNotes;

  /// No description provided for @resultWord.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get resultWord;

  /// No description provided for @resultCorrectionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Corrections'**
  String get resultCorrectionsHeading;

  /// No description provided for @resultBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get resultBackToHome;

  /// No description provided for @resultGradeLabel.
  ///
  /// In en, this message translates to:
  /// **'Grade: {grade}'**
  String resultGradeLabel(String grade);

  /// No description provided for @resultTimeUsed.
  ///
  /// In en, this message translates to:
  /// **'Time used: {duration}'**
  String resultTimeUsed(String duration);

  /// No description provided for @resultDurationFormat.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m {seconds}s'**
  String resultDurationFormat(int minutes, int seconds);

  /// No description provided for @resultLeftBlank.
  ///
  /// In en, this message translates to:
  /// **'(left blank)'**
  String get resultLeftBlank;

  /// No description provided for @resultNoMatchChosen.
  ///
  /// In en, this message translates to:
  /// **'(no match chosen)'**
  String get resultNoMatchChosen;

  /// No description provided for @resultCorrectAnswerInline.
  ///
  /// In en, this message translates to:
  /// **'correct: {answer}'**
  String resultCorrectAnswerInline(String answer);

  /// No description provided for @resultYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer: {answer}'**
  String resultYourAnswer(String answer);

  /// No description provided for @resultCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {answer}'**
  String resultCorrectAnswer(String answer);

  /// No description provided for @examExitDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit the exam?'**
  String get examExitDialogTitle;

  /// No description provided for @examExitDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Your exam is still in progress and has not been submitted. Closing now will not submit your answers, but they are saved - you can resume by logging in again before the deadline. Close anyway?'**
  String get examExitDialogContent;

  /// No description provided for @examStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get examStay;

  /// No description provided for @examTimeUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up'**
  String get examTimeUpTitle;

  /// No description provided for @examTimeUpContent.
  ///
  /// In en, this message translates to:
  /// **'Your exam was submitted automatically because the time allowed for it ended.'**
  String get examTimeUpContent;

  /// No description provided for @examSubmitDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit exam?'**
  String get examSubmitDialogTitle;

  /// No description provided for @examSubmitDialogContent.
  ///
  /// In en, this message translates to:
  /// **'You have answered {answered} of {total} questions. Once submitted you cannot change your answers.'**
  String examSubmitDialogContent(int answered, int total);

  /// No description provided for @examSubmitConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get examSubmitConfirmButton;

  /// No description provided for @examQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String examQuestionOf(int current, int total);

  /// No description provided for @examMarksLabel.
  ///
  /// In en, this message translates to:
  /// **'{marks} marks'**
  String examMarksLabel(String marks);

  /// No description provided for @examUnflagTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unflag question'**
  String get examUnflagTooltip;

  /// No description provided for @examFlagTooltip.
  ///
  /// In en, this message translates to:
  /// **'Flag for review'**
  String get examFlagTooltip;

  /// No description provided for @examSubmitExamButton.
  ///
  /// In en, this message translates to:
  /// **'Submit exam'**
  String get examSubmitExamButton;

  /// No description provided for @examQuestionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get examQuestionsHeading;

  /// No description provided for @examFillInHint.
  ///
  /// In en, this message translates to:
  /// **'Type your answer'**
  String get examFillInHint;

  /// No description provided for @examNumericHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get examNumericHint;

  /// No description provided for @examEssayHint.
  ///
  /// In en, this message translates to:
  /// **'Write your answer'**
  String get examEssayHint;

  /// No description provided for @examMatchingChooseHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a match'**
  String get examMatchingChooseHint;

  /// No description provided for @examStartHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review your details before you begin'**
  String get examStartHeaderSubtitle;

  /// No description provided for @examStartStudentInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get examStartStudentInfoTitle;

  /// No description provided for @examStartNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get examStartNameLabel;

  /// No description provided for @examStartExamNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Exam number'**
  String get examStartExamNumberLabel;

  /// No description provided for @examStartClassLabel.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get examStartClassLabel;

  /// No description provided for @examStartExamInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam details'**
  String get examStartExamInfoTitle;

  /// No description provided for @examStartSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get examStartSubjectLabel;

  /// No description provided for @examStartDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get examStartDurationLabel;

  /// No description provided for @examStartDurationValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String examStartDurationValue(int minutes);

  /// No description provided for @examStartQuestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get examStartQuestionsLabel;

  /// No description provided for @examStartTotalMarksLabel.
  ///
  /// In en, this message translates to:
  /// **'Total marks'**
  String get examStartTotalMarksLabel;

  /// No description provided for @examStartPassMarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Pass mark'**
  String get examStartPassMarkLabel;

  /// No description provided for @examStartNegativeMarkingNote.
  ///
  /// In en, this message translates to:
  /// **'{marks} marks deducted for each wrong answer'**
  String examStartNegativeMarkingNote(String marks);

  /// No description provided for @examStartInstructionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get examStartInstructionsTitle;

  /// No description provided for @examStartWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you begin'**
  String get examStartWarningTitle;

  /// No description provided for @examStartWarningBody.
  ///
  /// In en, this message translates to:
  /// **'Once you start, the exam fills your screen and stays locked until you submit or the timer runs out. Make sure you are ready and will not be disturbed.'**
  String get examStartWarningBody;

  /// No description provided for @examStartBeginButton.
  ///
  /// In en, this message translates to:
  /// **'Start exam'**
  String get examStartBeginButton;

  /// No description provided for @examStartResumeButton.
  ///
  /// In en, this message translates to:
  /// **'Resume exam'**
  String get examStartResumeButton;

  /// No description provided for @examStartResumeBanner.
  ///
  /// In en, this message translates to:
  /// **'You already started this exam - {remaining} left.'**
  String examStartResumeBanner(String remaining);

  /// No description provided for @examStartBackButton.
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get examStartBackButton;

  /// No description provided for @calculatorTooltip.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get calculatorTooltip;

  /// No description provided for @calculatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get calculatorTitle;

  /// No description provided for @calculatorCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get calculatorCloseButton;

  /// No description provided for @examsListTitle.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get examsListTitle;

  /// No description provided for @examsListNewExamButton.
  ///
  /// In en, this message translates to:
  /// **'New exam'**
  String get examsListNewExamButton;

  /// No description provided for @examsListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No exams yet'**
  String get examsListEmpty;

  /// No description provided for @examsListUnknownSubject.
  ///
  /// In en, this message translates to:
  /// **'Unknown subject'**
  String get examsListUnknownSubject;

  /// No description provided for @examsListUnknownClass.
  ///
  /// In en, this message translates to:
  /// **'Unknown class'**
  String get examsListUnknownClass;

  /// No description provided for @examsListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{subject} - {className} - {count, plural, =1{1 question} other{{count} questions}}'**
  String examsListSubtitle(String subject, String className, int count);

  /// No description provided for @examStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get examStatusDraft;

  /// No description provided for @examStatusPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get examStatusPendingApproval;

  /// No description provided for @examStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get examStatusScheduled;

  /// No description provided for @examStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get examStatusOpen;

  /// No description provided for @examStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get examStatusClosed;

  /// No description provided for @examStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get examStatusArchived;

  /// No description provided for @questionTypeSingleChoice.
  ///
  /// In en, this message translates to:
  /// **'Single choice'**
  String get questionTypeSingleChoice;

  /// No description provided for @questionTypeMultiSelect.
  ///
  /// In en, this message translates to:
  /// **'Multiple select'**
  String get questionTypeMultiSelect;

  /// No description provided for @questionTypeTrueFalse.
  ///
  /// In en, this message translates to:
  /// **'True / False'**
  String get questionTypeTrueFalse;

  /// No description provided for @questionTypeFillIn.
  ///
  /// In en, this message translates to:
  /// **'Fill in the blank'**
  String get questionTypeFillIn;

  /// No description provided for @questionTypeNumeric.
  ///
  /// In en, this message translates to:
  /// **'Numeric'**
  String get questionTypeNumeric;

  /// No description provided for @questionTypeMatching.
  ///
  /// In en, this message translates to:
  /// **'Matching'**
  String get questionTypeMatching;

  /// No description provided for @questionTypeEssay.
  ///
  /// In en, this message translates to:
  /// **'Essay'**
  String get questionTypeEssay;

  /// No description provided for @releasePolicyImmediateWithCorrections.
  ///
  /// In en, this message translates to:
  /// **'Immediate, with corrections'**
  String get releasePolicyImmediateWithCorrections;

  /// No description provided for @releasePolicyScoreOnly.
  ///
  /// In en, this message translates to:
  /// **'Immediate, score only'**
  String get releasePolicyScoreOnly;

  /// No description provided for @releasePolicyTeacherReleases.
  ///
  /// In en, this message translates to:
  /// **'Teacher releases'**
  String get releasePolicyTeacherReleases;

  /// No description provided for @questionBankImportedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question imported} other{{count} questions imported}}'**
  String questionBankImportedSnackbar(int count);

  /// No description provided for @questionBankTitle.
  ///
  /// In en, this message translates to:
  /// **'Question bank'**
  String get questionBankTitle;

  /// No description provided for @questionBankBulkImportButton.
  ///
  /// In en, this message translates to:
  /// **'Bulk import (CSV)'**
  String get questionBankBulkImportButton;

  /// No description provided for @questionBankNewQuestionButton.
  ///
  /// In en, this message translates to:
  /// **'New question'**
  String get questionBankNewQuestionButton;

  /// No description provided for @questionBankNoSubjects.
  ///
  /// In en, this message translates to:
  /// **'No subjects available yet.'**
  String get questionBankNoSubjects;

  /// No description provided for @questionBankNoQuestions.
  ///
  /// In en, this message translates to:
  /// **'No questions in this subject yet'**
  String get questionBankNoQuestions;

  /// No description provided for @questionBankItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{type} - {difficulty} - {marks} marks'**
  String questionBankItemSubtitle(String type, String difficulty, String marks);

  /// No description provided for @questionBankImportDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Bulk import questions (CSV)'**
  String get questionBankImportDialogTitle;

  /// No description provided for @questionBankImportDialogHint.
  ///
  /// In en, this message translates to:
  /// **'One row per question; every type can be mixed in the same file. Only type, stem and marks are required - leave the columns a type doesn\'t need blank.'**
  String get questionBankImportDialogHint;

  /// No description provided for @questionBankCopyHeaderTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy header to clipboard'**
  String get questionBankCopyHeaderTooltip;

  /// No description provided for @questionBankCsvContentLabel.
  ///
  /// In en, this message translates to:
  /// **'CSV content'**
  String get questionBankCsvContentLabel;

  /// No description provided for @questionBankImportButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get questionBankImportButton;

  /// No description provided for @questionEditorTrueOption.
  ///
  /// In en, this message translates to:
  /// **'True'**
  String get questionEditorTrueOption;

  /// No description provided for @questionEditorFalseOption.
  ///
  /// In en, this message translates to:
  /// **'False'**
  String get questionEditorFalseOption;

  /// No description provided for @questionEditorNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New question'**
  String get questionEditorNewTitle;

  /// No description provided for @questionEditorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit question'**
  String get questionEditorEditTitle;

  /// No description provided for @questionEditorTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Question type'**
  String get questionEditorTypeLabel;

  /// No description provided for @questionEditorTypeValue.
  ///
  /// In en, this message translates to:
  /// **'Type: {type}'**
  String questionEditorTypeValue(String type);

  /// No description provided for @questionEditorStemLabel.
  ///
  /// In en, this message translates to:
  /// **'Question stem'**
  String get questionEditorStemLabel;

  /// No description provided for @questionEditorMarksLabel.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get questionEditorMarksLabel;

  /// No description provided for @questionEditorTopicLabel.
  ///
  /// In en, this message translates to:
  /// **'Topic (optional)'**
  String get questionEditorTopicLabel;

  /// No description provided for @questionEditorTopicNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get questionEditorTopicNone;

  /// No description provided for @questionEditorExplanationLabel.
  ///
  /// In en, this message translates to:
  /// **'Explanation shown in corrections (optional)'**
  String get questionEditorExplanationLabel;

  /// No description provided for @questionEditorSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save question'**
  String get questionEditorSaveButton;

  /// No description provided for @questionEditorOptionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get questionEditorOptionsHeading;

  /// No description provided for @questionEditorOptionTextHint.
  ///
  /// In en, this message translates to:
  /// **'Option text'**
  String get questionEditorOptionTextHint;

  /// No description provided for @questionEditorAddOption.
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get questionEditorAddOption;

  /// No description provided for @questionEditorAcceptedAnswersHeading.
  ///
  /// In en, this message translates to:
  /// **'Accepted answers'**
  String get questionEditorAcceptedAnswersHeading;

  /// No description provided for @questionEditorAcceptedAnswersHint.
  ///
  /// In en, this message translates to:
  /// **'Matched case-insensitively, whitespace trimmed'**
  String get questionEditorAcceptedAnswersHint;

  /// No description provided for @questionEditorAcceptedAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Accepted answer'**
  String get questionEditorAcceptedAnswerHint;

  /// No description provided for @questionEditorAddAcceptedAnswer.
  ///
  /// In en, this message translates to:
  /// **'Add accepted answer'**
  String get questionEditorAddAcceptedAnswer;

  /// No description provided for @questionEditorCorrectValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct value'**
  String get questionEditorCorrectValueLabel;

  /// No description provided for @questionEditorToleranceLabel.
  ///
  /// In en, this message translates to:
  /// **'Tolerance (+/-)'**
  String get questionEditorToleranceLabel;

  /// No description provided for @questionEditorMatchingPairsHeading.
  ///
  /// In en, this message translates to:
  /// **'Matching pairs'**
  String get questionEditorMatchingPairsHeading;

  /// No description provided for @questionEditorMatchingPairsHint.
  ///
  /// In en, this message translates to:
  /// **'Each row is one correct pair; the right column is shuffled for the student'**
  String get questionEditorMatchingPairsHint;

  /// No description provided for @questionEditorLeftItemHint.
  ///
  /// In en, this message translates to:
  /// **'Left item'**
  String get questionEditorLeftItemHint;

  /// No description provided for @questionEditorRightItemHint.
  ///
  /// In en, this message translates to:
  /// **'Matching right item'**
  String get questionEditorRightItemHint;

  /// No description provided for @questionEditorAddPair.
  ///
  /// In en, this message translates to:
  /// **'Add pair'**
  String get questionEditorAddPair;

  /// No description provided for @questionEditorRubricLabel.
  ///
  /// In en, this message translates to:
  /// **'Marking rubric shown to the teacher (optional)'**
  String get questionEditorRubricLabel;

  /// No description provided for @examCreateTitleRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get examCreateTitleRequiredError;

  /// No description provided for @examCreateSubjectClassError.
  ///
  /// In en, this message translates to:
  /// **'Choose a subject and a class'**
  String get examCreateSubjectClassError;

  /// No description provided for @examCreateNoQuestionSelectedError.
  ///
  /// In en, this message translates to:
  /// **'Select at least one question'**
  String get examCreateNoQuestionSelectedError;

  /// No description provided for @examCreateAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'New exam'**
  String get examCreateAppBarTitle;

  /// No description provided for @examCreateTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Exam title'**
  String get examCreateTitleLabel;

  /// No description provided for @examOverviewSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get examOverviewSubject;

  /// No description provided for @examOverviewClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get examOverviewClass;

  /// No description provided for @examCreateDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get examCreateDurationLabel;

  /// No description provided for @examOverviewPassMark.
  ///
  /// In en, this message translates to:
  /// **'Pass mark'**
  String get examOverviewPassMark;

  /// No description provided for @examCreateOpensLabel.
  ///
  /// In en, this message translates to:
  /// **'Opens: {dateTime}'**
  String examCreateOpensLabel(String dateTime);

  /// No description provided for @examCreateClosesLabel.
  ///
  /// In en, this message translates to:
  /// **'Closes: {dateTime}'**
  String examCreateClosesLabel(String dateTime);

  /// No description provided for @examOverviewNavigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get examOverviewNavigation;

  /// No description provided for @examCreateFreeNavigation.
  ///
  /// In en, this message translates to:
  /// **'Free navigation'**
  String get examCreateFreeNavigation;

  /// No description provided for @examCreateForwardOnly.
  ///
  /// In en, this message translates to:
  /// **'Forward only'**
  String get examCreateForwardOnly;

  /// No description provided for @examCreateResultReleaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Result release'**
  String get examCreateResultReleaseLabel;

  /// No description provided for @examCreateShuffleQuestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Shuffle question order per student'**
  String get examCreateShuffleQuestionsLabel;

  /// No description provided for @examCreateShuffleOptionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Shuffle answer-option order per student'**
  String get examCreateShuffleOptionsLabel;

  /// No description provided for @examCreateShuffleOptionsHint.
  ///
  /// In en, this message translates to:
  /// **'Recommended: stops neighbours from comparing answer letters'**
  String get examCreateShuffleOptionsHint;

  /// No description provided for @examCreateQuestionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Questions ({count} selected)'**
  String examCreateQuestionsHeading(int count);

  /// No description provided for @examCreateNoQuestions.
  ///
  /// In en, this message translates to:
  /// **'No questions in this subject yet - add some in the question bank first.'**
  String get examCreateNoQuestions;

  /// No description provided for @examCreateQuestionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{type} - {marks} marks'**
  String examCreateQuestionSubtitle(String type, String marks);

  /// No description provided for @examCreateSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Create exam (draft)'**
  String get examCreateSubmitButton;

  /// No description provided for @examWord.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get examWord;

  /// No description provided for @examDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Exam not found'**
  String get examDetailNotFound;

  /// No description provided for @examDetailPublishedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Exam published'**
  String get examDetailPublishedSnackbar;

  /// No description provided for @examDetailReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (required, for the audit log)'**
  String get examDetailReasonLabel;

  /// No description provided for @examDetailForceSubmitPrompt.
  ///
  /// In en, this message translates to:
  /// **'Force-submit this attempt?'**
  String get examDetailForceSubmitPrompt;

  /// No description provided for @examDetailGrantTimePrompt.
  ///
  /// In en, this message translates to:
  /// **'Grant 10 extra minutes?'**
  String get examDetailGrantTimePrompt;

  /// No description provided for @examDetailReopenPrompt.
  ///
  /// In en, this message translates to:
  /// **'Reopen this attempt?'**
  String get examDetailReopenPrompt;

  /// No description provided for @examDetailAwardMarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Award marks'**
  String get examDetailAwardMarksTitle;

  /// No description provided for @examDetailMarksOutOfLabel.
  ///
  /// In en, this message translates to:
  /// **'Marks (out of {max})'**
  String examDetailMarksOutOfLabel(String max);

  /// No description provided for @attemptStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get attemptStatusInProgress;

  /// No description provided for @attemptStatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get attemptStatusSubmitted;

  /// No description provided for @attemptStatusAutoSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Auto-submitted'**
  String get attemptStatusAutoSubmitted;

  /// No description provided for @attemptStatusAdminSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Force-submitted'**
  String get attemptStatusAdminSubmitted;

  /// No description provided for @attemptStatusGraded.
  ///
  /// In en, this message translates to:
  /// **'Graded'**
  String get attemptStatusGraded;

  /// No description provided for @attemptStatusPartiallyGraded.
  ///
  /// In en, this message translates to:
  /// **'Awaiting marking'**
  String get attemptStatusPartiallyGraded;

  /// No description provided for @attemptStatusReleased.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get attemptStatusReleased;

  /// No description provided for @examTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get examTabOverview;

  /// No description provided for @examTabStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get examTabStudents;

  /// No description provided for @examTabMonitor.
  ///
  /// In en, this message translates to:
  /// **'Monitor'**
  String get examTabMonitor;

  /// No description provided for @examTabMarking.
  ///
  /// In en, this message translates to:
  /// **'Marking'**
  String get examTabMarking;

  /// No description provided for @examTabResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get examTabResults;

  /// No description provided for @examTabItemAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Item analysis'**
  String get examTabItemAnalysis;

  /// No description provided for @examOverviewStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get examOverviewStatus;

  /// No description provided for @examOverviewDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get examOverviewDuration;

  /// No description provided for @examDurationMinutesValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String examDurationMinutesValue(int minutes);

  /// No description provided for @examOverviewWindowOpens.
  ///
  /// In en, this message translates to:
  /// **'Window opens'**
  String get examOverviewWindowOpens;

  /// No description provided for @examOverviewWindowCloses.
  ///
  /// In en, this message translates to:
  /// **'Window closes'**
  String get examOverviewWindowCloses;

  /// No description provided for @examOverviewTotalMarks.
  ///
  /// In en, this message translates to:
  /// **'Total marks'**
  String get examOverviewTotalMarks;

  /// No description provided for @examOverviewQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get examOverviewQuestions;

  /// No description provided for @examOverviewFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get examOverviewFree;

  /// No description provided for @examOverviewForwardOnly.
  ///
  /// In en, this message translates to:
  /// **'Forward only'**
  String get examOverviewForwardOnly;

  /// No description provided for @examOverviewReleasePolicy.
  ///
  /// In en, this message translates to:
  /// **'Release policy'**
  String get examOverviewReleasePolicy;

  /// No description provided for @examOverviewShuffleQuestions.
  ///
  /// In en, this message translates to:
  /// **'Shuffle questions'**
  String get examOverviewShuffleQuestions;

  /// No description provided for @examOverviewShuffleOptions.
  ///
  /// In en, this message translates to:
  /// **'Shuffle options'**
  String get examOverviewShuffleOptions;

  /// No description provided for @examDetailPublishButton.
  ///
  /// In en, this message translates to:
  /// **'Publish exam'**
  String get examDetailPublishButton;

  /// No description provided for @examDetailPublishedNotice.
  ///
  /// In en, this message translates to:
  /// **'This exam is published; its questions and window are frozen.'**
  String get examDetailPublishedNotice;

  /// No description provided for @examDetailAssignedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} assigned'**
  String examDetailAssignedCount(int count);

  /// No description provided for @examDetailAssignStudentsButton.
  ///
  /// In en, this message translates to:
  /// **'Assign students'**
  String get examDetailAssignStudentsButton;

  /// No description provided for @examDetailNoStudentsAssigned.
  ///
  /// In en, this message translates to:
  /// **'No students assigned yet'**
  String get examDetailNoStudentsAssigned;

  /// No description provided for @examDetailGenerateCodesButton.
  ///
  /// In en, this message translates to:
  /// **'Generate login codes'**
  String get examDetailGenerateCodesButton;

  /// No description provided for @examDetailGenerateCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate new login codes?'**
  String get examDetailGenerateCodesTitle;

  /// No description provided for @examDetailGenerateCodesContent.
  ///
  /// In en, this message translates to:
  /// **'Generate a fresh exam number for all {count} assigned student(s)? Their previous numbers will stop working.'**
  String examDetailGenerateCodesContent(int count);

  /// No description provided for @examDetailGenerateCodesConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get examDetailGenerateCodesConfirmButton;

  /// No description provided for @examDetailCodesGeneratedTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 login code generated} other{{count} login codes generated}}'**
  String examDetailCodesGeneratedTitle(int count);

  /// No description provided for @examDetailNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get examDetailNotStarted;

  /// No description provided for @examDetailFocusLossSuffix.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{ - 1 focus loss} other{ - {count} focus losses}}'**
  String examDetailFocusLossSuffix(int count);

  /// No description provided for @examDetailPlus10MinButton.
  ///
  /// In en, this message translates to:
  /// **'+10 min'**
  String get examDetailPlus10MinButton;

  /// No description provided for @examDetailForceSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Force-submit'**
  String get examDetailForceSubmitButton;

  /// No description provided for @examDetailReopenButton.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get examDetailReopenButton;

  /// No description provided for @examDetailNoEssaysPending.
  ///
  /// In en, this message translates to:
  /// **'No essays awaiting marking'**
  String get examDetailNoEssaysPending;

  /// No description provided for @examDetailQuestionTextUnavailable.
  ///
  /// In en, this message translates to:
  /// **'(question text unavailable)'**
  String get examDetailQuestionTextUnavailable;

  /// No description provided for @examDetailBlankAnswer.
  ///
  /// In en, this message translates to:
  /// **'(blank)'**
  String get examDetailBlankAnswer;

  /// No description provided for @examDetailMarkButton.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get examDetailMarkButton;

  /// No description provided for @examDetailAutoReleaseNotice.
  ///
  /// In en, this message translates to:
  /// **'This exam releases results automatically; there is nothing to approve here.'**
  String get examDetailAutoReleaseNotice;

  /// No description provided for @examDetailNoGradedResults.
  ///
  /// In en, this message translates to:
  /// **'No graded results yet'**
  String get examDetailNoGradedResults;

  /// No description provided for @examDetailPrintResultSlipsButton.
  ///
  /// In en, this message translates to:
  /// **'Print result slips'**
  String get examDetailPrintResultSlipsButton;

  /// No description provided for @examDetailResultsScoreLine.
  ///
  /// In en, this message translates to:
  /// **'{score}/{maxScore} - {grade}'**
  String examDetailResultsScoreLine(
    String score,
    String maxScore,
    String grade,
  );

  /// No description provided for @examDetailReleaseButton.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get examDetailReleaseButton;

  /// No description provided for @examDetailItemAnalysisUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Item analysis is available once this exam is published'**
  String get examDetailItemAnalysisUnavailable;

  /// No description provided for @examDetailNoGradedAttempts.
  ///
  /// In en, this message translates to:
  /// **'No graded attempts yet'**
  String get examDetailNoGradedAttempts;

  /// No description provided for @examDetailItemAnalysisIntro.
  ///
  /// In en, this message translates to:
  /// **'Based on {count, plural, =1{1 graded attempt} other{{count} graded attempts}}. Difficulty is the average share of marks earned on each question (higher means easier). Discrimination compares the top and bottom 27% of students by overall score on each question: 0.3+ is a well-behaved item, below 0.2 (or negative) is worth reviewing.'**
  String examDetailItemAnalysisIntro(int count);

  /// No description provided for @examDetailItemAnalysisTooFew.
  ///
  /// In en, this message translates to:
  /// **' Too few graded attempts yet to compute it.'**
  String get examDetailItemAnalysisTooFew;

  /// No description provided for @examDetailColumnNumber.
  ///
  /// In en, this message translates to:
  /// **'#'**
  String get examDetailColumnNumber;

  /// No description provided for @examDetailColumnQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get examDetailColumnQuestion;

  /// No description provided for @examDetailColumnType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get examDetailColumnType;

  /// No description provided for @examDetailColumnMarks.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get examDetailColumnMarks;

  /// No description provided for @examDetailColumnAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get examDetailColumnAnswered;

  /// No description provided for @examDetailColumnDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get examDetailColumnDifficulty;

  /// No description provided for @examDetailColumnDiscrimination.
  ///
  /// In en, this message translates to:
  /// **'Discrimination'**
  String get examDetailColumnDiscrimination;

  /// No description provided for @examDetailEveryoneAssigned.
  ///
  /// In en, this message translates to:
  /// **'Every student in this class is already assigned'**
  String get examDetailEveryoneAssigned;

  /// No description provided for @examDetailAssignButton.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get examDetailAssignButton;

  /// No description provided for @resultsUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload results'**
  String get resultsUploadTitle;

  /// No description provided for @resultsUploadIntro.
  ///
  /// In en, this message translates to:
  /// **'For marks from a paper exam, practical or any assessment not taken on a computer. Each row becomes a result tied to the student\'s exam number, visible alongside their CBT results.'**
  String get resultsUploadIntro;

  /// No description provided for @resultsUploadAssessmentTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Assessment title'**
  String get resultsUploadAssessmentTitleLabel;

  /// No description provided for @resultsUploadMaxScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Max score'**
  String get resultsUploadMaxScoreLabel;

  /// No description provided for @resultsUploadMaxScoreError.
  ///
  /// In en, this message translates to:
  /// **'Max score must be a number'**
  String get resultsUploadMaxScoreError;

  /// No description provided for @resultsUploadPassMarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Pass mark (optional)'**
  String get resultsUploadPassMarkLabel;

  /// No description provided for @resultsUploadPassMarkHint.
  ///
  /// In en, this message translates to:
  /// **'Defaults to 50% of max score'**
  String get resultsUploadPassMarkHint;

  /// No description provided for @resultsUploadImportedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result imported} other{{count} results imported}}'**
  String resultsUploadImportedCount(int count);

  /// No description provided for @academicSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Academic setup'**
  String get academicSetupTitle;

  /// No description provided for @academicSetupTabSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get academicSetupTabSessions;

  /// No description provided for @academicSetupTabClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get academicSetupTabClasses;

  /// No description provided for @academicSetupTabSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get academicSetupTabSubjects;

  /// No description provided for @academicSetupTabTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get academicSetupTabTopics;

  /// No description provided for @academicSetupNewSessionLabel.
  ///
  /// In en, this message translates to:
  /// **'New session, e.g. 2026/2027'**
  String get academicSetupNewSessionLabel;

  /// No description provided for @academicSetupAddSessionButton.
  ///
  /// In en, this message translates to:
  /// **'Add session'**
  String get academicSetupAddSessionButton;

  /// No description provided for @academicSetupActiveChip.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get academicSetupActiveChip;

  /// No description provided for @academicSetupCreateSessionFirstError.
  ///
  /// In en, this message translates to:
  /// **'Create an academic session first'**
  String get academicSetupCreateSessionFirstError;

  /// No description provided for @academicSetupSessionLabel.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get academicSetupSessionLabel;

  /// No description provided for @academicSetupClassNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Class name, e.g. Form 4A'**
  String get academicSetupClassNameLabel;

  /// No description provided for @academicSetupLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level, e.g. Form 4'**
  String get academicSetupLevelLabel;

  /// No description provided for @academicSetupAddClassButton.
  ///
  /// In en, this message translates to:
  /// **'Add class'**
  String get academicSetupAddClassButton;

  /// No description provided for @academicSetupSubjectNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject name, e.g. Mathematics'**
  String get academicSetupSubjectNameLabel;

  /// No description provided for @academicSetupSubjectCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code, e.g. MATH'**
  String get academicSetupSubjectCodeLabel;

  /// No description provided for @academicSetupAddSubjectButton.
  ///
  /// In en, this message translates to:
  /// **'Add subject'**
  String get academicSetupAddSubjectButton;

  /// No description provided for @academicSetupCreateSubjectFirstError.
  ///
  /// In en, this message translates to:
  /// **'Create a subject first'**
  String get academicSetupCreateSubjectFirstError;

  /// No description provided for @academicSetupTopicNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Topic name'**
  String get academicSetupTopicNameLabel;

  /// No description provided for @academicSetupAddTopicButton.
  ///
  /// In en, this message translates to:
  /// **'Add topic'**
  String get academicSetupAddTopicButton;

  /// No description provided for @studentsScreenCreateClassFirst.
  ///
  /// In en, this message translates to:
  /// **'Create a class first (Academic setup)'**
  String get studentsScreenCreateClassFirst;

  /// No description provided for @studentsScreenLoginsCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 login created} other{{count} logins created}}'**
  String studentsScreenLoginsCreatedTitle(int count);

  /// No description provided for @studentsScreenWriteDownWarning.
  ///
  /// In en, this message translates to:
  /// **'Write these down or print them now - each exam number stops working once a new one is generated.'**
  String get studentsScreenWriteDownWarning;

  /// No description provided for @studentsScreenColumnName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get studentsScreenColumnName;

  /// No description provided for @studentsScreenColumnExamNumber.
  ///
  /// In en, this message translates to:
  /// **'Exam number'**
  String get studentsScreenColumnExamNumber;

  /// No description provided for @studentsScreenPrintSlipsButton.
  ///
  /// In en, this message translates to:
  /// **'Print slips'**
  String get studentsScreenPrintSlipsButton;

  /// No description provided for @studentsScreenDoneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get studentsScreenDoneButton;

  /// No description provided for @studentsScreenGenerateClassCodesButton.
  ///
  /// In en, this message translates to:
  /// **'Generate codes for class'**
  String get studentsScreenGenerateClassCodesButton;

  /// No description provided for @studentsScreenGenerateClassCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate new codes for the whole class?'**
  String get studentsScreenGenerateClassCodesTitle;

  /// No description provided for @studentsScreenGenerateClassCodesContent.
  ///
  /// In en, this message translates to:
  /// **'Generate a fresh exam number for all {count} student(s) in this class? Their previous numbers will stop working.'**
  String studentsScreenGenerateClassCodesContent(int count);

  /// No description provided for @studentsScreenRegenerateCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate a new login code?'**
  String get studentsScreenRegenerateCodeTitle;

  /// No description provided for @studentsScreenRegenerateCodeContent.
  ///
  /// In en, this message translates to:
  /// **'Generate a new exam number for {name}? The old number will stop working.'**
  String studentsScreenRegenerateCodeContent(String name);

  /// No description provided for @studentsScreenRegenerateButton.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get studentsScreenRegenerateButton;

  /// No description provided for @studentsScreenNewCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'New login code for {name}'**
  String studentsScreenNewCodeTitle(String name);

  /// No description provided for @studentsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get studentsScreenTitle;

  /// No description provided for @studentsScreenAddStudentsButton.
  ///
  /// In en, this message translates to:
  /// **'Add students'**
  String get studentsScreenAddStudentsButton;

  /// No description provided for @studentsScreenChooseClassHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a class'**
  String get studentsScreenChooseClassHint;

  /// No description provided for @studentsScreenNoStudents.
  ///
  /// In en, this message translates to:
  /// **'No students in this class yet'**
  String get studentsScreenNoStudents;

  /// No description provided for @studentsDialogTypeOneNameError.
  ///
  /// In en, this message translates to:
  /// **'Type at least one name, one per line'**
  String get studentsDialogTypeOneNameError;

  /// No description provided for @studentsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add students'**
  String get studentsDialogTitle;

  /// No description provided for @studentsDialogTypeNamesTab.
  ///
  /// In en, this message translates to:
  /// **'Type names'**
  String get studentsDialogTypeNamesTab;

  /// No description provided for @studentsDialogPasteCsvTab.
  ///
  /// In en, this message translates to:
  /// **'Paste CSV'**
  String get studentsDialogPasteCsvTab;

  /// No description provided for @studentsDialogOneNamePerLine.
  ///
  /// In en, this message translates to:
  /// **'One full name per line'**
  String get studentsDialogOneNamePerLine;

  /// No description provided for @studentsDialogCsvHeaderHint.
  ///
  /// In en, this message translates to:
  /// **'Header row required: fullName,className (gender and matricule optional)'**
  String get studentsDialogCsvHeaderHint;

  /// No description provided for @studentsDialogGenerateButton.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get studentsDialogGenerateButton;

  /// No description provided for @teachersScreenAccountCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Teacher account for {name}'**
  String teachersScreenAccountCreatedTitle(String name);

  /// No description provided for @teachersScreenWriteDownWarning.
  ///
  /// In en, this message translates to:
  /// **'Write this down or print it now - the password cannot be shown again.'**
  String get teachersScreenWriteDownWarning;

  /// No description provided for @teachersScreenUsernameLine.
  ///
  /// In en, this message translates to:
  /// **'Username: {username}'**
  String teachersScreenUsernameLine(String username);

  /// No description provided for @teachersScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get teachersScreenTitle;

  /// No description provided for @teachersScreenAddTeacherButton.
  ///
  /// In en, this message translates to:
  /// **'Add teacher'**
  String get teachersScreenAddTeacherButton;

  /// No description provided for @teachersScreenNoTeachers.
  ///
  /// In en, this message translates to:
  /// **'No teachers yet'**
  String get teachersScreenNoTeachers;

  /// No description provided for @teachersScreenNoSubjectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{username} - no subjects assigned'**
  String teachersScreenNoSubjectsSubtitle(String username);

  /// No description provided for @teachersScreenSubjectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{username} - {subjects}'**
  String teachersScreenSubjectsSubtitle(String username, String subjects);

  /// No description provided for @teachersScreenAssignSubjectButton.
  ///
  /// In en, this message translates to:
  /// **'Assign subject'**
  String get teachersScreenAssignSubjectButton;

  /// No description provided for @teachersScreenCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get teachersScreenCreateButton;

  /// No description provided for @auditLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get auditLogTitle;

  /// No description provided for @auditLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sensitive actions recorded yet'**
  String get auditLogEmpty;

  /// No description provided for @auditLogActorLine.
  ///
  /// In en, this message translates to:
  /// **'{actor} - {entity} {entityId}'**
  String auditLogActorLine(String actor, String entity, String entityId);

  /// No description provided for @auditLogReasonLine.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String auditLogReasonLine(String reason);

  /// No description provided for @aboutNavTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutNavTitle;

  /// No description provided for @aboutVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersionLabel(String version);

  /// No description provided for @aboutWhatIsLumenTitle.
  ///
  /// In en, this message translates to:
  /// **'What is Lumen?'**
  String get aboutWhatIsLumenTitle;

  /// No description provided for @aboutWhatIsLumenBody.
  ///
  /// In en, this message translates to:
  /// **'Lumen is an offline-first computer-based testing (CBT) system built for Cameroonian schools. It runs entirely on the school\'s own computers with no internet connection required: SuperAdmins and Teachers set up classes, subjects and question banks, Teachers author and schedule timed exams, and students sit them on a lab of networked machines using only an exam number issued fresh for each sitting. Answers are auto-saved and auto-submitted when time runs out, essays are marked by hand, and results, item analysis and school-wide statistics are available the moment grading is done.'**
  String get aboutWhatIsLumenBody;

  /// No description provided for @aboutInstallationTitle.
  ///
  /// In en, this message translates to:
  /// **'This installation'**
  String get aboutInstallationTitle;

  /// No description provided for @aboutInstallationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No school profile has been set up yet.'**
  String get aboutInstallationUnavailable;

  /// No description provided for @aboutDeveloperTitle.
  ///
  /// In en, this message translates to:
  /// **'Developed by'**
  String get aboutDeveloperTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
