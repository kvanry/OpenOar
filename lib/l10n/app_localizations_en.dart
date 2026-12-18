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

  @override
  String get freeRowTitle => 'FREE ROW';

  @override
  String get freeRowSubtitle => 'LIVE S4 TELEMETRY & SERIAL TESTBED';

  @override
  String get rowerStatusConnected => 'CONNECTED';

  @override
  String get rowerStatusConnecting => 'CONNECTING';

  @override
  String get rowerStatusScanning => 'SCANNING';

  @override
  String get rowerStatusDisconnected => 'DISCONNECTED';

  @override
  String get rowerStatusPermissionDenied => 'USB PERMISSION DENIED';

  @override
  String get rowerStatusError => 'CONNECTION ERROR';

  @override
  String get rowerMockBadge => 'SIM';

  @override
  String get rowerConnectAction => 'CONNECT ROWER';

  @override
  String get rowerDisconnectAction => 'DISCONNECT';

  @override
  String get rowerResetSessionAction => 'RESET';

  @override
  String get rowerDevicePickerTitle => 'SELECT ROWER SOURCE';

  @override
  String get rowerScanUsbButton => 'SCAN USB';

  @override
  String get rowerUseMockButton => 'USE MOCK SIMULATOR';

  @override
  String get rowerNoUsbDevices =>
      'No USB serial devices detected. Plug in the WaterRower S4 via USB OTG and tap SCAN USB, or use the Mock Simulator.';

  @override
  String rowerUsbIdsLabel(String vid, String pid) {
    return 'VID: $vid  PID: $pid';
  }

  @override
  String get rowerFailureNoDevices => 'No USB serial devices found.';

  @override
  String get rowerFailurePermissionDenied =>
      'USB permission denied. Reconnect cable and accept the prompt.';

  @override
  String get rowerFailurePortOpen => 'Could not open USB serial port.';

  @override
  String get rowerFailureDetached => 'USB cable detached.';

  @override
  String get rowerFailureUnsupported =>
      'Physical USB Host requires Android. Use Mock Simulator here.';

  @override
  String get rowerFailureUnexpected => 'Unexpected USB serial error.';

  @override
  String get metricSplit500m => '/500M SPLIT';

  @override
  String get metricStrokeRate => 'STROKE RATE';

  @override
  String get metricSpmUnit => 'SPM';

  @override
  String get metricDistance => 'DISTANCE';

  @override
  String get metricMetersUnit => 'm';

  @override
  String get metricElapsed => 'ELAPSED';

  @override
  String get metricWatts => 'POWER';

  @override
  String get metricWattsUnit => 'W';

  @override
  String get metricCalories => 'CALORIES';

  @override
  String get metricKcalUnit => 'kcal';

  @override
  String get metricTotalStrokes => 'STROKES';

  @override
  String get metricSpeed => 'SPEED';

  @override
  String get metricSpeedUnit => 'm/s';

  @override
  String get metricHeartRate => 'HEART RATE';

  @override
  String get metricBpmUnit => 'BPM';

  @override
  String get strokePhaseDrive => 'DRIVE';

  @override
  String get strokePhaseRecovery => 'RECOVERY';

  @override
  String get strokePhaseIdle => 'IDLE';

  @override
  String get serialMonitorTitle => 'RAW SERIAL LOG';

  @override
  String get serialMonitorClear => 'CLEAR';

  @override
  String serialMonitorFramesCount(int count) {
    return '$count FRAMES';
  }

  @override
  String get serialMonitorEmpty => 'Waiting for USB Serial frames (TX/RX)...';
}
