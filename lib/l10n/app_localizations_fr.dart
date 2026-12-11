// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Lumen';

  @override
  String get splashTagline => 'APPRENDRE · S\'ENTRAÎNER · EXCELLER';

  @override
  String get splashContinueButton => 'Continuer';

  @override
  String get splashPoweredBy => 'Propulsé par Empire Tech';

  @override
  String get commonDashboard => 'Tableau de bord';

  @override
  String get roleAdministrator => 'Administrateur';

  @override
  String get roleTeacher => 'Enseignant';

  @override
  String get roleStudent => 'Élève';

  @override
  String get commonRequired => 'Obligatoire';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonYes => 'Oui';

  @override
  String get commonNo => 'Non';

  @override
  String commonWelcome(String name) {
    return 'Bienvenue, $name';
  }

  @override
  String get commonLogOut => 'Se déconnecter';

  @override
  String get commonChangePassword => 'Changer le mot de passe';

  @override
  String get commonBrowseForFile => 'Parcourir...';

  @override
  String get commonFilePickError =>
      'Impossible de lire ce fichier. Vérifiez qu\'il s\'agit d\'un fichier CSV valide.';

  @override
  String get commonOk => 'OK';

  @override
  String get setupTitle => 'Configurer Lumen';

  @override
  String get setupSubtitle =>
      'Cette étape ne s\'exécute qu\'une seule fois, au premier lancement, pour créer le profil de votre établissement et le compte administrateur.';

  @override
  String get setupSchoolSectionTitle => 'Établissement';

  @override
  String get setupSchoolNameLabel => 'Nom de l\'établissement';

  @override
  String get setupMottoLabel => 'Devise (facultatif)';

  @override
  String get setupGradingScaleLabel => 'Barème de notation';

  @override
  String get setupGradeScaleGce => 'GCE (A à U)';

  @override
  String get setupGradeScaleFr => 'Francophone (0 à 20)';

  @override
  String get setupLanguageLabel => 'Langue';

  @override
  String get setupAdminSectionTitle => 'Compte administrateur';

  @override
  String get setupFullNameLabel => 'Nom complet';

  @override
  String get setupUsernameLabel => 'Nom d\'utilisateur';

  @override
  String get setupPasswordLabel => 'Mot de passe';

  @override
  String get setupConfirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get setupPasswordTooShort => 'Au moins 8 caractères';

  @override
  String get setupPasswordMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get setupSubmitButton => 'Créer le compte et continuer';

  @override
  String get loginStudentSubtitle =>
      'Entrez votre numéro d\'examen pour commencer';

  @override
  String get loginStaffSubtitle => 'Connexion du personnel';

  @override
  String get loginExamNumberLabel => 'Numéro d\'examen';

  @override
  String get loginSubmitButton => 'Se connecter';

  @override
  String get loginAdminButton => 'Connexion administrateur';

  @override
  String get loginBackButton => 'Retour à la connexion par numéro d\'examen';

  @override
  String get changePasswordTitle => 'Changer le mot de passe';

  @override
  String get changePasswordForcedTitle => 'Définir un nouveau mot de passe';

  @override
  String get changePasswordForcedSubtitle =>
      'Ceci est un mot de passe temporaire. Choisissez-en un nouveau avant de continuer.';

  @override
  String get changePasswordCurrentLabel => 'Mot de passe actuel';

  @override
  String get changePasswordNewLabel => 'Nouveau mot de passe';

  @override
  String get changePasswordHint =>
      'Au moins 8 caractères, avec une lettre et un chiffre';

  @override
  String get changePasswordConfirmLabel => 'Confirmer le nouveau mot de passe';

  @override
  String get changePasswordMismatchError =>
      'Les mots de passe ne correspondent pas';

  @override
  String get changePasswordSubmitButton => 'Changer le mot de passe';

  @override
  String get changePasswordSuccessSnackbar => 'Mot de passe modifié';

  @override
  String get adminHomeTitle => 'Lumen - Administrateur';

  @override
  String get adminFallbackName => 'Administrateur';

  @override
  String get adminCardAcademicTitle => 'Configuration académique';

  @override
  String get adminCardAcademicSubtitle =>
      'Sessions, classes, matières et sujets';

  @override
  String get adminCardStudentsTitle => 'Élèves';

  @override
  String get adminCardStudentsSubtitle =>
      'Créer des identifiants, gérer les classes, réinitialiser les codes PIN';

  @override
  String get adminCardTeachersTitle => 'Enseignants';

  @override
  String get adminCardTeachersSubtitle =>
      'Créer des comptes, attribuer des matières';

  @override
  String get adminCardQuestionsTitle => 'Banque de questions';

  @override
  String get adminCardQuestionsSubtitle =>
      'Créer et modifier des questions pour chaque matière';

  @override
  String get adminCardExamsTitle => 'Examens';

  @override
  String get adminCardExamsSubtitle =>
      'Créer, publier, surveiller et publier les résultats';

  @override
  String get adminCardResultsUploadTitle => 'Importer des résultats';

  @override
  String get adminCardResultsUploadSubtitle =>
      'Enregistrer en masse les notes d\'examens papier ou de travaux pratiques';

  @override
  String get adminCardAuditLogTitle => 'Journal d\'audit';

  @override
  String get adminCardAuditLogSubtitle =>
      'Chaque action sensible, avec ses motifs';

  @override
  String get adminCardStatisticsTitle => 'Statistiques';

  @override
  String get adminCardStatisticsSubtitle =>
      'Résultats et performances de toute l\'école';

  @override
  String get teacherHomeTitle => 'Lumen - Enseignant';

  @override
  String get teacherFallbackName => 'Enseignant';

  @override
  String get teacherNoSubjectsAssigned =>
      'Aucune matière ne vous a encore été attribuée. Demandez à votre administrateur de vous en attribuer une.';

  @override
  String get teacherCardQuestionsTitle => 'Banque de questions';

  @override
  String get teacherCardQuestionsSubtitle =>
      'Créer et modifier des questions pour vos matières';

  @override
  String get teacherCardExamsTitle => 'Examens';

  @override
  String get teacherCardExamsSubtitle =>
      'Créer, publier, surveiller et noter vos examens';

  @override
  String get teacherCardStatisticsTitle => 'Statistiques';

  @override
  String get teacherCardStatisticsSubtitle =>
      'Résultats et performances de vos matières';

  @override
  String get statisticsPageTitle => 'Statistiques';

  @override
  String get statisticsOverviewSection => 'Vue d\'ensemble';

  @override
  String get statKpiStudents => 'Élèves';

  @override
  String get statKpiTeachers => 'Enseignants';

  @override
  String get statKpiClasses => 'Classes';

  @override
  String get statKpiExams => 'Examens';

  @override
  String get statKpiAveragePercentage => 'Score moyen';

  @override
  String get statKpiPassRate => 'Taux de réussite';

  @override
  String get statisticsClassPerformanceSection => 'Performance par classe';

  @override
  String get statisticsSubjectPerformanceSection => 'Performance par matière';

  @override
  String get statisticsScoreDistributionSection => 'Répartition des scores';

  @override
  String get statisticsTopPerformersSection => 'Meilleurs élèves';

  @override
  String statisticsStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$_temp0';
  }

  @override
  String get statisticsNoData => 'Pas encore assez de résultats enregistrés.';

  @override
  String get statisticsViewAllButton => 'Voir toutes les statistiques';

  @override
  String get studentHomeTitle => 'Lumen - Élève';

  @override
  String get studentFlashcardsTitle => 'Réviser avec des fiches';

  @override
  String get studentFlashcardsSubtitle =>
      'Pratiquez à votre rythme - non noté et non enregistré.';

  @override
  String get studentFlashcardsButton => 'Ouvrir les fiches';

  @override
  String get studentHallOfFameTitle => 'Tableau d\'honneur';

  @override
  String get studentHallOfFameSubtitle =>
      'Découvrez le classement de votre classe selon la moyenne des notes publiées.';

  @override
  String get studentHallOfFameButton => 'Voir le tableau d\'honneur';

  @override
  String gamificationLevelLine(int level, String levelTitle) {
    return 'Niveau $level - $levelTitle';
  }

  @override
  String gamificationXp(int xp) {
    return '$xp XP';
  }

  @override
  String gamificationProgressLine(int current, int total) {
    return '$current / $total XP avant le niveau suivant';
  }

  @override
  String gamificationStreak(int streak) {
    return '$streak victoire(s) consécutive(s)';
  }

  @override
  String get badgeFirstExamLabel => 'Premier examen';

  @override
  String get badgeFirstExamDescription => 'A terminé son premier examen';

  @override
  String get badgeOnARollLabel => 'En forme';

  @override
  String get badgeOnARollDescription => 'A réussi 3 examens de suite';

  @override
  String get badgeUnstoppableLabel => 'Inarrêtable';

  @override
  String get badgeUnstoppableDescription => 'A réussi 7 examens de suite';

  @override
  String get badgeHighAchieverLabel => 'Excellent résultat';

  @override
  String get badgeHighAchieverDescription =>
      'A obtenu 90 % ou plus à un examen';

  @override
  String get badgePerfectScoreLabel => 'Score parfait';

  @override
  String get badgePerfectScoreDescription =>
      'A obtenu un score parfait de 100 %';

  @override
  String get badgeHonorRollLabel => 'Tableau d\'honneur';

  @override
  String get badgeHonorRollDescription => 'Moyenne générale de 80 % ou plus';

  @override
  String destResumeExam(String examTitle) {
    return 'Reprendre : $examTitle';
  }

  @override
  String destReadyToStart(String examTitle) {
    return 'Prêt à commencer : $examTitle';
  }

  @override
  String destDurationMinutes(int minutes) {
    return 'Durée : $minutes minutes.';
  }

  @override
  String get destResumeExamButton => 'Reprendre l\'examen';

  @override
  String get destEnterExamButton => 'Commencer l\'examen';

  @override
  String get destResultPendingTitle => 'Votre résultat est en préparation';

  @override
  String get destResultPendingSubtitle =>
      'Revenez une fois que votre enseignant l\'aura publié.';

  @override
  String destResultAvailable(String grade, String percentage) {
    return 'Résultat disponible : $grade ($percentage %)';
  }

  @override
  String get destPass => 'Admis(e)';

  @override
  String get destNotPass => 'Non admis(e)';

  @override
  String get destViewResultButton => 'Voir le résultat';

  @override
  String get destNoExamTitle => 'Aucun examen disponible pour le moment';

  @override
  String get destNoExamSubtitle => 'Revenez plus tard.';

  @override
  String get hallOfFameEmpty =>
      'Personne dans votre classe n\'a encore de résultat publié.';

  @override
  String hallOfFameResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
    );
    return '$_temp0';
  }

  @override
  String get difficultyEasy => 'Facile';

  @override
  String get difficultyMedium => 'Moyen';

  @override
  String get difficultyHard => 'Difficile';

  @override
  String get flashcardsTitle => 'Fiches de révision';

  @override
  String get flashcardsSetupTitle => 'Réviser avec des fiches';

  @override
  String get flashcardsSetupSubtitle =>
      'Révisez les questions de la banque à votre rythme. Ceci est uniquement pour vous entraîner - rien n\'est noté ni enregistré.';

  @override
  String get flashcardsSubjectLabel => 'Matière';

  @override
  String get flashcardsTopicLabel => 'Sujet (facultatif)';

  @override
  String get flashcardsAnyTopic => 'Tous les sujets';

  @override
  String get flashcardsDifficultyLabel => 'Difficulté (facultative)';

  @override
  String get flashcardsAnyDifficulty => 'Toutes les difficultés';

  @override
  String get flashcardsStartButton => 'Commencer à réviser';

  @override
  String get flashcardsNoneFound =>
      'Aucune question ne correspond à ce filtre. Essayez un autre sujet ou une autre difficulté.';

  @override
  String flashcardsCardOf(int current, int total) {
    return 'Fiche $current sur $total';
  }

  @override
  String get flashcardsEndSession => 'Terminer la session';

  @override
  String get flashcardsPrevious => 'Précédent';

  @override
  String get flashcardsNext => 'Suivant';

  @override
  String get flashcardsShowAnswer => 'Afficher la réponse';

  @override
  String get flashcardsHideAnswer => 'Masquer la réponse';

  @override
  String get flashcardsShuffle => 'Mélanger les fiches';

  @override
  String get flashcardsTapToReveal =>
      'Touchez cette fiche pour révéler la réponse';

  @override
  String get flashcardsAnswerLabel => 'Réponse';

  @override
  String get flashcardsAnswerNotSpecified => 'Non précisé';

  @override
  String get flashcardsEssayWithNotes =>
      'Question ouverte - consultez les notes modèles ci-dessous.';

  @override
  String get flashcardsEssayNoNotes =>
      'Question ouverte - comparez votre réponse avec vos notes de cours.';

  @override
  String get resultWord => 'Résultat';

  @override
  String get resultCorrectionsHeading => 'Corrections';

  @override
  String get resultBackToHome => 'Retour à l\'accueil';

  @override
  String resultGradeLabel(String grade) {
    return 'Note : $grade';
  }

  @override
  String resultTimeUsed(String duration) {
    return 'Temps utilisé : $duration';
  }

  @override
  String resultDurationFormat(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get resultLeftBlank => '(laissé en blanc)';

  @override
  String get resultNoMatchChosen => '(aucune correspondance choisie)';

  @override
  String resultCorrectAnswerInline(String answer) {
    return 'correct : $answer';
  }

  @override
  String resultYourAnswer(String answer) {
    return 'Votre réponse : $answer';
  }

  @override
  String resultCorrectAnswer(String answer) {
    return 'Réponse correcte : $answer';
  }

  @override
  String get examExitDialogTitle => 'Quitter l\'examen ?';

  @override
  String get examExitDialogContent =>
      'Votre examen est toujours en cours et n\'a pas été soumis. Fermer maintenant ne soumettra pas vos réponses, mais elles sont enregistrées - vous pourrez reprendre en vous reconnectant avant l\'échéance. Fermer quand même ?';

  @override
  String get examStay => 'Rester';

  @override
  String get examTimeUpTitle => 'Temps écoulé';

  @override
  String get examTimeUpContent =>
      'Votre examen a été soumis automatiquement car le temps alloué est terminé.';

  @override
  String get examSubmitDialogTitle => 'Soumettre l\'examen ?';

  @override
  String examSubmitDialogContent(int answered, int total) {
    return 'Vous avez répondu à $answered question(s) sur $total. Une fois soumis, vous ne pourrez plus modifier vos réponses.';
  }

  @override
  String get examSubmitConfirmButton => 'Soumettre';

  @override
  String examQuestionOf(int current, int total) {
    return 'Question $current sur $total';
  }

  @override
  String examMarksLabel(String marks) {
    return '$marks points';
  }

  @override
  String get examUnflagTooltip => 'Retirer le marquage';

  @override
  String get examFlagTooltip => 'Marquer pour révision';

  @override
  String get examSubmitExamButton => 'Soumettre l\'examen';

  @override
  String get examQuestionsHeading => 'Questions';

  @override
  String get examFillInHint => 'Saisissez votre réponse';

  @override
  String get examNumericHint => 'Entrez un nombre';

  @override
  String get examEssayHint => 'Rédigez votre réponse';

  @override
  String get examMatchingChooseHint => 'Choisissez une correspondance';

  @override
  String get examStartHeaderSubtitle =>
      'Vérifiez vos informations avant de commencer';

  @override
  String get examStartStudentInfoTitle => 'Élève';

  @override
  String get examStartNameLabel => 'Nom';

  @override
  String get examStartExamNumberLabel => 'Numéro d\'examen';

  @override
  String get examStartClassLabel => 'Classe';

  @override
  String get examStartExamInfoTitle => 'Détails de l\'examen';

  @override
  String get examStartSubjectLabel => 'Matière';

  @override
  String get examStartDurationLabel => 'Durée';

  @override
  String examStartDurationValue(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get examStartQuestionsLabel => 'Questions';

  @override
  String get examStartTotalMarksLabel => 'Note totale';

  @override
  String get examStartPassMarkLabel => 'Note de passage';

  @override
  String examStartNegativeMarkingNote(String marks) {
    return '$marks points déduits par mauvaise réponse';
  }

  @override
  String get examStartInstructionsTitle => 'Instructions';

  @override
  String get examStartWarningTitle => 'Avant de commencer';

  @override
  String get examStartWarningBody =>
      'Une fois commencé, l\'examen occupe tout l\'écran et reste verrouillé jusqu\'à la soumission ou la fin du temps imparti. Assurez-vous d\'être prêt(e) et de ne pas être dérangé(e).';

  @override
  String get examStartBeginButton => 'Commencer l\'examen';

  @override
  String get examStartResumeButton => 'Reprendre l\'examen';

  @override
  String examStartResumeBanner(String remaining) {
    return 'Vous avez déjà commencé cet examen - $remaining restant.';
  }

  @override
  String get examStartBackButton => 'Retour au tableau de bord';

  @override
  String get calculatorTooltip => 'Calculatrice';

  @override
  String get calculatorTitle => 'Calculatrice';

  @override
  String get calculatorCloseButton => 'Fermer';

  @override
  String get examsListTitle => 'Examens';

  @override
  String get examsListNewExamButton => 'Nouvel examen';

  @override
  String get examsListEmpty => 'Aucun examen pour le moment';

  @override
  String get examsListUnknownSubject => 'Matière inconnue';

  @override
  String get examsListUnknownClass => 'Classe inconnue';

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
  String get examStatusDraft => 'Brouillon';

  @override
  String get examStatusPendingApproval => 'En attente d\'approbation';

  @override
  String get examStatusScheduled => 'Programmé';

  @override
  String get examStatusOpen => 'Ouvert';

  @override
  String get examStatusClosed => 'Fermé';

  @override
  String get examStatusArchived => 'Archivé';

  @override
  String get questionTypeSingleChoice => 'Choix unique';

  @override
  String get questionTypeMultiSelect => 'Choix multiple';

  @override
  String get questionTypeTrueFalse => 'Vrai / Faux';

  @override
  String get questionTypeFillIn => 'Texte à compléter';

  @override
  String get questionTypeNumeric => 'Numérique';

  @override
  String get questionTypeMatching => 'Correspondance';

  @override
  String get questionTypeEssay => 'Rédaction';

  @override
  String get releasePolicyImmediateWithCorrections =>
      'Immédiat, avec corrections';

  @override
  String get releasePolicyScoreOnly => 'Immédiat, note seulement';

  @override
  String get releasePolicyTeacherReleases => 'Publié par l\'enseignant';

  @override
  String questionBankImportedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions importées',
      one: '1 question importée',
    );
    return '$_temp0';
  }

  @override
  String get questionBankTitle => 'Banque de questions';

  @override
  String get questionBankBulkImportButton => 'Import en masse (CSV)';

  @override
  String get questionBankNewQuestionButton => 'Nouvelle question';

  @override
  String get questionBankNoSubjects =>
      'Aucune matière disponible pour le moment.';

  @override
  String get questionBankNoQuestions =>
      'Aucune question dans cette matière pour le moment';

  @override
  String questionBankItemSubtitle(
    String type,
    String difficulty,
    String marks,
  ) {
    return '$type - $difficulty - $marks points';
  }

  @override
  String get questionBankImportDialogTitle =>
      'Importer des questions en masse (CSV)';

  @override
  String get questionBankImportDialogHint =>
      'Une ligne par question ; tous les types peuvent être mélangés dans le même fichier. Seuls le type, l\'énoncé et le barème sont obligatoires - laissez vides les colonnes qu\'un type n\'utilise pas.';

  @override
  String get questionBankCopyHeaderTooltip =>
      'Copier l\'en-tête dans le presse-papiers';

  @override
  String get questionBankCsvContentLabel => 'Contenu CSV';

  @override
  String get questionBankImportButton => 'Importer';

  @override
  String get questionEditorTrueOption => 'Vrai';

  @override
  String get questionEditorFalseOption => 'Faux';

  @override
  String get questionEditorNewTitle => 'Nouvelle question';

  @override
  String get questionEditorEditTitle => 'Modifier la question';

  @override
  String get questionEditorTypeLabel => 'Type de question';

  @override
  String questionEditorTypeValue(String type) {
    return 'Type : $type';
  }

  @override
  String get questionEditorStemLabel => 'Énoncé de la question';

  @override
  String get questionEditorMarksLabel => 'Barème';

  @override
  String get questionEditorTopicLabel => 'Sujet (facultatif)';

  @override
  String get questionEditorTopicNone => 'Aucun';

  @override
  String get questionEditorExplanationLabel =>
      'Explication affichée dans les corrections (facultative)';

  @override
  String get questionEditorSaveButton => 'Enregistrer la question';

  @override
  String get questionEditorOptionsHeading => 'Options';

  @override
  String get questionEditorOptionTextHint => 'Texte de l\'option';

  @override
  String get questionEditorAddOption => 'Ajouter une option';

  @override
  String get questionEditorAcceptedAnswersHeading => 'Réponses acceptées';

  @override
  String get questionEditorAcceptedAnswersHint =>
      'Comparaison insensible à la casse, espaces ignorés';

  @override
  String get questionEditorAcceptedAnswerHint => 'Réponse acceptée';

  @override
  String get questionEditorAddAcceptedAnswer => 'Ajouter une réponse acceptée';

  @override
  String get questionEditorCorrectValueLabel => 'Valeur correcte';

  @override
  String get questionEditorToleranceLabel => 'Tolérance (+/-)';

  @override
  String get questionEditorMatchingPairsHeading => 'Paires de correspondance';

  @override
  String get questionEditorMatchingPairsHint =>
      'Chaque ligne est une paire correcte ; la colonne de droite est mélangée pour l\'élève';

  @override
  String get questionEditorLeftItemHint => 'Élément de gauche';

  @override
  String get questionEditorRightItemHint => 'Élément correspondant à droite';

  @override
  String get questionEditorAddPair => 'Ajouter une paire';

  @override
  String get questionEditorRubricLabel =>
      'Grille de correction affichée à l\'enseignant (facultative)';

  @override
  String get examCreateTitleRequiredError => 'Le titre est obligatoire';

  @override
  String get examCreateSubjectClassError =>
      'Choisissez une matière et une classe';

  @override
  String get examCreateNoQuestionSelectedError =>
      'Sélectionnez au moins une question';

  @override
  String get examCreateAppBarTitle => 'Nouvel examen';

  @override
  String get examCreateTitleLabel => 'Titre de l\'examen';

  @override
  String get examOverviewSubject => 'Matière';

  @override
  String get examOverviewClass => 'Classe';

  @override
  String get examCreateDurationLabel => 'Durée (minutes)';

  @override
  String get examOverviewPassMark => 'Note de passage';

  @override
  String examCreateOpensLabel(String dateTime) {
    return 'Ouvre : $dateTime';
  }

  @override
  String examCreateClosesLabel(String dateTime) {
    return 'Ferme : $dateTime';
  }

  @override
  String get examOverviewNavigation => 'Navigation';

  @override
  String get examCreateFreeNavigation => 'Navigation libre';

  @override
  String get examCreateForwardOnly => 'Avancer uniquement';

  @override
  String get examCreateResultReleaseLabel => 'Publication des résultats';

  @override
  String get examCreateShuffleQuestionsLabel =>
      'Mélanger l\'ordre des questions par élève';

  @override
  String get examCreateShuffleOptionsLabel =>
      'Mélanger l\'ordre des options par élève';

  @override
  String get examCreateShuffleOptionsHint =>
      'Recommandé : empêche les voisins de comparer les lettres des réponses';

  @override
  String examCreateQuestionsHeading(int count) {
    return 'Questions ($count sélectionnée(s))';
  }

  @override
  String get examCreateNoQuestions =>
      'Aucune question dans cette matière pour le moment - ajoutez-en d\'abord dans la banque de questions.';

  @override
  String examCreateQuestionSubtitle(String type, String marks) {
    return '$type - $marks points';
  }

  @override
  String get examCreateSubmitButton => 'Créer l\'examen (brouillon)';

  @override
  String get examWord => 'Examen';

  @override
  String get examDetailNotFound => 'Examen introuvable';

  @override
  String get examDetailPublishedSnackbar => 'Examen publié';

  @override
  String get examDetailReasonLabel =>
      'Motif (obligatoire, pour le journal d\'audit)';

  @override
  String get examDetailForceSubmitPrompt =>
      'Forcer la soumission de cette tentative ?';

  @override
  String get examDetailGrantTimePrompt =>
      'Accorder 10 minutes supplémentaires ?';

  @override
  String get examDetailReopenPrompt => 'Réouvrir cette tentative ?';

  @override
  String get examDetailAwardMarksTitle => 'Attribuer les points';

  @override
  String examDetailMarksOutOfLabel(String max) {
    return 'Points (sur $max)';
  }

  @override
  String get attemptStatusInProgress => 'En cours';

  @override
  String get attemptStatusSubmitted => 'Soumis';

  @override
  String get attemptStatusAutoSubmitted => 'Soumis automatiquement';

  @override
  String get attemptStatusAdminSubmitted => 'Soumis de force';

  @override
  String get attemptStatusGraded => 'Noté';

  @override
  String get attemptStatusPartiallyGraded => 'En attente de correction';

  @override
  String get attemptStatusReleased => 'Publié';

  @override
  String get examTabOverview => 'Aperçu';

  @override
  String get examTabStudents => 'Élèves';

  @override
  String get examTabMonitor => 'Surveillance';

  @override
  String get examTabMarking => 'Correction';

  @override
  String get examTabResults => 'Résultats';

  @override
  String get examTabItemAnalysis => 'Analyse des questions';

  @override
  String get examOverviewStatus => 'Statut';

  @override
  String get examOverviewDuration => 'Durée';

  @override
  String examDurationMinutesValue(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get examOverviewWindowOpens => 'Ouverture';

  @override
  String get examOverviewWindowCloses => 'Fermeture';

  @override
  String get examOverviewTotalMarks => 'Total des points';

  @override
  String get examOverviewQuestions => 'Questions';

  @override
  String get examOverviewFree => 'Libre';

  @override
  String get examOverviewForwardOnly => 'Avancer uniquement';

  @override
  String get examOverviewReleasePolicy => 'Publication des résultats';

  @override
  String get examOverviewShuffleQuestions => 'Mélanger les questions';

  @override
  String get examOverviewShuffleOptions => 'Mélanger les options';

  @override
  String get examDetailPublishButton => 'Publier l\'examen';

  @override
  String get examDetailPublishedNotice =>
      'Cet examen est publié ; ses questions et sa fenêtre sont figées.';

  @override
  String examDetailAssignedCount(int count) {
    return '$count assigné(s)';
  }

  @override
  String get examDetailAssignStudentsButton => 'Assigner des élèves';

  @override
  String get examDetailNoStudentsAssigned =>
      'Aucun élève assigné pour le moment';

  @override
  String get examDetailGenerateCodesButton => 'Générer des codes de connexion';

  @override
  String get examDetailGenerateCodesTitle =>
      'Générer de nouveaux codes de connexion ?';

  @override
  String examDetailGenerateCodesContent(int count) {
    return 'Générer un nouveau numéro d\'examen pour les $count élève(s) assigné(s) ? Leurs anciens numéros ne fonctionneront plus.';
  }

  @override
  String get examDetailGenerateCodesConfirmButton => 'Générer';

  @override
  String examDetailCodesGeneratedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count codes de connexion générés',
      one: '1 code de connexion généré',
    );
    return '$_temp0';
  }

  @override
  String get examDetailNotStarted => 'Non commencé';

  @override
  String examDetailFocusLossSuffix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' - $count pertes de concentration',
      one: ' - 1 perte de concentration',
    );
    return '$_temp0';
  }

  @override
  String get examDetailPlus10MinButton => '+10 min';

  @override
  String get examDetailForceSubmitButton => 'Soumettre de force';

  @override
  String get examDetailReopenButton => 'Réouvrir';

  @override
  String get examDetailNoEssaysPending =>
      'Aucune rédaction en attente de correction';

  @override
  String get examDetailQuestionTextUnavailable =>
      '(texte de la question indisponible)';

  @override
  String get examDetailBlankAnswer => '(vide)';

  @override
  String get examDetailMarkButton => 'Corriger';

  @override
  String get examDetailAutoReleaseNotice =>
      'Cet examen publie ses résultats automatiquement ; il n\'y a rien à approuver ici.';

  @override
  String get examDetailNoGradedResults => 'Aucun résultat noté pour le moment';

  @override
  String get examDetailPrintResultSlipsButton => 'Imprimer les bulletins';

  @override
  String examDetailResultsScoreLine(
    String score,
    String maxScore,
    String grade,
  ) {
    return '$score/$maxScore - $grade';
  }

  @override
  String get examDetailReleaseButton => 'Publier';

  @override
  String get examDetailItemAnalysisUnavailable =>
      'L\'analyse des questions sera disponible une fois cet examen publié';

  @override
  String get examDetailNoGradedAttempts =>
      'Aucune tentative notée pour le moment';

  @override
  String examDetailItemAnalysisIntro(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tentatives notées',
      one: '1 tentative notée',
    );
    return 'Basé sur $_temp0. La difficulté est la part moyenne des points obtenus sur chaque question (plus elle est élevée, plus la question est facile). La discrimination compare les 27 % meilleurs et les 27 % plus faibles élèves selon leur score global sur chaque question : 0,3 ou plus est une bonne question, en dessous de 0,2 (ou négatif) mérite d\'être révisé.';
  }

  @override
  String get examDetailItemAnalysisTooFew =>
      ' Trop peu de tentatives notées pour le calculer.';

  @override
  String get examDetailColumnNumber => '#';

  @override
  String get examDetailColumnQuestion => 'Question';

  @override
  String get examDetailColumnType => 'Type';

  @override
  String get examDetailColumnMarks => 'Points';

  @override
  String get examDetailColumnAnswered => 'Répondu';

  @override
  String get examDetailColumnDifficulty => 'Difficulté';

  @override
  String get examDetailColumnDiscrimination => 'Discrimination';

  @override
  String get examDetailEveryoneAssigned =>
      'Tous les élèves de cette classe sont déjà assignés';

  @override
  String get examDetailAssignButton => 'Assigner';

  @override
  String get resultsUploadTitle => 'Importer des résultats';

  @override
  String get resultsUploadIntro =>
      'Pour les notes d\'un examen papier, d\'un travail pratique ou de toute évaluation non réalisée sur ordinateur. Chaque ligne devient un résultat lié au numéro d\'examen de l\'élève, visible avec ses résultats CBT.';

  @override
  String get resultsUploadAssessmentTitleLabel => 'Titre de l\'évaluation';

  @override
  String get resultsUploadMaxScoreLabel => 'Note maximale';

  @override
  String get resultsUploadMaxScoreError =>
      'La note maximale doit être un nombre';

  @override
  String get resultsUploadPassMarkLabel => 'Note de passage (facultative)';

  @override
  String get resultsUploadPassMarkHint =>
      'Par défaut, 50 % de la note maximale';

  @override
  String resultsUploadImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats importés',
      one: '1 résultat importé',
    );
    return '$_temp0';
  }

  @override
  String get academicSetupTitle => 'Configuration académique';

  @override
  String get academicSetupTabSessions => 'Sessions';

  @override
  String get academicSetupTabClasses => 'Classes';

  @override
  String get academicSetupTabSubjects => 'Matières';

  @override
  String get academicSetupTabTopics => 'Sujets';

  @override
  String get academicSetupNewSessionLabel =>
      'Nouvelle session, p. ex. 2026/2027';

  @override
  String get academicSetupAddSessionButton => 'Ajouter une session';

  @override
  String get academicSetupActiveChip => 'Active';

  @override
  String get academicSetupCreateSessionFirstError =>
      'Créez d\'abord une session académique';

  @override
  String get academicSetupSessionLabel => 'Session';

  @override
  String get academicSetupClassNameLabel => 'Nom de la classe, p. ex. 4ème A';

  @override
  String get academicSetupLevelLabel => 'Niveau, p. ex. 4ème';

  @override
  String get academicSetupAddClassButton => 'Ajouter une classe';

  @override
  String get academicSetupSubjectNameLabel =>
      'Nom de la matière, p. ex. Mathématiques';

  @override
  String get academicSetupSubjectCodeLabel => 'Code, p. ex. MATH';

  @override
  String get academicSetupAddSubjectButton => 'Ajouter une matière';

  @override
  String get academicSetupCreateSubjectFirstError =>
      'Créez d\'abord une matière';

  @override
  String get academicSetupTopicNameLabel => 'Nom du sujet';

  @override
  String get academicSetupAddTopicButton => 'Ajouter un sujet';

  @override
  String get studentsScreenCreateClassFirst =>
      'Créez d\'abord une classe (Configuration académique)';

  @override
  String studentsScreenLoginsCreatedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count identifiants créés',
      one: '1 identifiant créé',
    );
    return '$_temp0';
  }

  @override
  String get studentsScreenWriteDownWarning =>
      'Notez ceci ou imprimez-le maintenant - chaque numéro d\'examen cesse de fonctionner dès qu\'un nouveau est généré.';

  @override
  String get studentsScreenColumnName => 'Nom';

  @override
  String get studentsScreenColumnExamNumber => 'Numéro d\'examen';

  @override
  String get studentsScreenPrintSlipsButton => 'Imprimer les fiches';

  @override
  String get studentsScreenDoneButton => 'Terminé';

  @override
  String get studentsScreenGenerateClassCodesButton =>
      'Générer les codes pour la classe';

  @override
  String get studentsScreenGenerateClassCodesTitle =>
      'Générer de nouveaux codes pour toute la classe ?';

  @override
  String studentsScreenGenerateClassCodesContent(int count) {
    return 'Générer un nouveau numéro d\'examen pour les $count élève(s) de cette classe ? Leurs anciens numéros ne fonctionneront plus.';
  }

  @override
  String get studentsScreenRegenerateCodeTitle =>
      'Générer un nouveau code de connexion ?';

  @override
  String studentsScreenRegenerateCodeContent(String name) {
    return 'Générer un nouveau numéro d\'examen pour $name ? L\'ancien numéro ne fonctionnera plus.';
  }

  @override
  String get studentsScreenRegenerateButton => 'Nouveau code';

  @override
  String studentsScreenNewCodeTitle(String name) {
    return 'Nouveau code de connexion pour $name';
  }

  @override
  String get studentsScreenTitle => 'Élèves';

  @override
  String get studentsScreenAddStudentsButton => 'Ajouter des élèves';

  @override
  String get studentsScreenChooseClassHint => 'Choisissez une classe';

  @override
  String get studentsScreenNoStudents =>
      'Aucun élève dans cette classe pour le moment';

  @override
  String get studentsDialogTypeOneNameError =>
      'Saisissez au moins un nom, un par ligne';

  @override
  String get studentsDialogTitle => 'Ajouter des élèves';

  @override
  String get studentsDialogTypeNamesTab => 'Saisir les noms';

  @override
  String get studentsDialogPasteCsvTab => 'Coller un CSV';

  @override
  String get studentsDialogOneNamePerLine => 'Un nom complet par ligne';

  @override
  String get studentsDialogCsvHeaderHint =>
      'Ligne d\'en-tête requise : fullName,className (genre et matricule facultatifs)';

  @override
  String get studentsDialogGenerateButton => 'Générer';

  @override
  String teachersScreenAccountCreatedTitle(String name) {
    return 'Compte enseignant pour $name';
  }

  @override
  String get teachersScreenWriteDownWarning =>
      'Notez ceci ou imprimez-le maintenant - le mot de passe ne pourra plus être affiché.';

  @override
  String teachersScreenUsernameLine(String username) {
    return 'Nom d\'utilisateur : $username';
  }

  @override
  String get teachersScreenTitle => 'Enseignants';

  @override
  String get teachersScreenAddTeacherButton => 'Ajouter un enseignant';

  @override
  String get teachersScreenNoTeachers => 'Aucun enseignant pour le moment';

  @override
  String teachersScreenNoSubjectsSubtitle(String username) {
    return '$username - aucune matière assignée';
  }

  @override
  String teachersScreenSubjectsSubtitle(String username, String subjects) {
    return '$username - $subjects';
  }

  @override
  String get teachersScreenAssignSubjectButton => 'Assigner une matière';

  @override
  String get teachersScreenCreateButton => 'Créer';

  @override
  String get auditLogTitle => 'Journal d\'audit';

  @override
  String get auditLogEmpty =>
      'Aucune action sensible enregistrée pour le moment';

  @override
  String auditLogActorLine(String actor, String entity, String entityId) {
    return '$actor - $entity $entityId';
  }

  @override
  String auditLogReasonLine(String reason) {
    return 'Motif : $reason';
  }

  @override
  String get aboutNavTitle => 'À propos';

  @override
  String aboutVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get aboutWhatIsLumenTitle => 'Qu\'est-ce que Lumen ?';

  @override
  String get aboutWhatIsLumenBody =>
      'Lumen est un système d\'examen assisté par ordinateur (CBT) conçu pour les établissements scolaires camerounais, fonctionnant entièrement hors ligne sur les ordinateurs de l\'école, sans connexion internet requise. Les administrateurs et enseignants configurent les classes, matières et banques de questions, les enseignants créent et programment des examens chronométrés, et les élèves les passent sur un parc de machines en réseau en utilisant uniquement un numéro d\'examen généré pour chaque session. Les réponses sont enregistrées automatiquement et soumises à l\'expiration du temps, les rédactions sont corrigées manuellement, et les résultats, l\'analyse des items et les statistiques de l\'établissement sont disponibles dès la fin de la correction.';

  @override
  String get aboutInstallationTitle => 'Cette installation';

  @override
  String get aboutInstallationUnavailable =>
      'Aucun profil d\'établissement n\'a encore été configuré.';

  @override
  String get aboutDeveloperTitle => 'Développé par';
}
