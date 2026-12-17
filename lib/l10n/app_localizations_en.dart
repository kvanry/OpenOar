// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Open Oar';

  @override
  String get brandTitle => 'OPEN OAR';

  @override
  String get selectRowerProfileSubtitle => 'SELECT ROWER PROFILE';

  @override
  String get savedProfilesSectionTitle => 'SAVED PROFILES';

  @override
  String get signInWithGoogle => 'SIGN IN WITH GOOGLE';

  @override
  String get addProfileWithGoogle => 'ADD PROFILE WITH GOOGLE';

  @override
  String get removeProfileDialogTitle => 'Remove Profile?';

  @override
  String removeProfileDialogMessage(String displayName) {
    return 'Remove $displayName from saved profiles on this device?';
  }

  @override
  String get cancelButtonUpper => 'CANCEL';

  @override
  String get removeButtonUpper => 'REMOVE';

  @override
  String get dismissErrorTooltip => 'Dismiss error';

  @override
  String get removeProfileTooltip => 'Remove profile';

  @override
  String get setupProfileTitle => 'SETUP PROFILE';

  @override
  String get yourNameLabel => 'YOUR NAME';

  @override
  String get enterRowerNameHint => 'Enter your rower name';

  @override
  String get saveAndContinue => 'SAVE & CONTINUE';

  @override
  String welcomeUser(String displayName) {
    return 'Welcome $displayName';
  }

  @override
  String get exitProfile => 'Exit Profile';

  @override
  String get defaultRowerInitial => 'R';

  @override
  String dashboardGreeting(String displayName) {
    return 'COMMAND DECK • $displayName';
  }

  @override
  String get dashboardSubtitle => 'READY FOR LAUNCH';

  @override
  String get startGameButton => 'START GAME';

  @override
  String get freeRowButton => 'FREE ROW';

  @override
  String get startGameComingSoon =>
      'Game mode launching soon — connect your rower to play.';

  @override
  String get freeRowComingSoon =>
      'Free Row mode launching soon — telemetry deck standing by.';

  @override
  String get todaysPlansTitle => 'TODAY\'S PLANS';

  @override
  String get noPlansToday => 'No plans scheduled for today.';

  @override
  String planTargetSummary(int distance, int minutes) {
    return '${distance}m • $minutes min';
  }

  @override
  String get activeGoalsTitle => 'ACTIVE GOALS';

  @override
  String get recentWorkoutsTitle => '7-DAY TELEMETRY';

  @override
  String get metricDistanceLabel => 'DISTANCE (M)';

  @override
  String get metricCaloriesLabel => 'CALORIES (KCAL)';

  @override
  String get metricDurationLabel => 'ACTIVE (MIN)';

  @override
  String totalDistanceStat(int meters) {
    return '$meters m';
  }

  @override
  String totalCaloriesStat(int calories) {
    return '$calories kcal';
  }

  @override
  String totalDurationStat(int minutes) {
    return '$minutes min';
  }

  @override
  String goalProgressMeters(int current, int target) {
    return '$current / $target m';
  }

  @override
  String goalProgressCalories(int current, int target) {
    return '$current / $target kcal';
  }

  @override
  String goalProgressGeneric(int current, int target) {
    return '$current / $target';
  }

  @override
  String get dashboardLoadError => 'Unable to load dashboard telemetry.';

  @override
  String get retryButton => 'RETRY';
}
