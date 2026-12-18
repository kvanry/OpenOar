import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'Open Oar'**
  String get appTitle;

  /// Uppercase brand wordmark shown on the login screen
  ///
  /// In en, this message translates to:
  /// **'OPEN OAR'**
  String get brandTitle;

  /// Subtitle below the brand title on the login screen
  ///
  /// In en, this message translates to:
  /// **'SELECT ROWER PROFILE'**
  String get selectRowerProfileSubtitle;

  /// Section header above the list of saved rower profiles
  ///
  /// In en, this message translates to:
  /// **'SAVED PROFILES'**
  String get savedProfilesSectionTitle;

  /// Primary login button label when no saved profiles exist
  ///
  /// In en, this message translates to:
  /// **'SIGN IN WITH GOOGLE'**
  String get signInWithGoogle;

  /// Primary login button label when saved profiles already exist
  ///
  /// In en, this message translates to:
  /// **'ADD PROFILE WITH GOOGLE'**
  String get addProfileWithGoogle;

  /// Confirmation dialog title when removing a saved profile
  ///
  /// In en, this message translates to:
  /// **'Remove Profile?'**
  String get removeProfileDialogTitle;

  /// Confirmation dialog body when removing a saved profile
  ///
  /// In en, this message translates to:
  /// **'Remove {displayName} from saved profiles on this device?'**
  String removeProfileDialogMessage(String displayName);

  /// Uppercase cancel action label
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get cancelButtonUpper;

  /// Uppercase destructive remove action label
  ///
  /// In en, this message translates to:
  /// **'REMOVE'**
  String get removeButtonUpper;

  /// Tooltip for closing an error banner
  ///
  /// In en, this message translates to:
  /// **'Dismiss error'**
  String get dismissErrorTooltip;

  /// Tooltip for removing a saved profile from the list
  ///
  /// In en, this message translates to:
  /// **'Remove profile'**
  String get removeProfileTooltip;

  /// Headline on the first-time profile setup screen
  ///
  /// In en, this message translates to:
  /// **'SETUP PROFILE'**
  String get setupProfileTitle;

  /// Label above the rower name input field
  ///
  /// In en, this message translates to:
  /// **'YOUR NAME'**
  String get yourNameLabel;

  /// Hint text inside the rower name input field
  ///
  /// In en, this message translates to:
  /// **'Enter your rower name'**
  String get enterRowerNameHint;

  /// Submit button label on the profile setup screen
  ///
  /// In en, this message translates to:
  /// **'SAVE & CONTINUE'**
  String get saveAndContinue;

  /// Greeting shown on the welcome screen after login
  ///
  /// In en, this message translates to:
  /// **'Welcome {displayName}'**
  String welcomeUser(String displayName);

  /// Button label to switch away from the active rower profile
  ///
  /// In en, this message translates to:
  /// **'Exit Profile'**
  String get exitProfile;

  /// Fallback single-character avatar initial when a rower name is empty
  ///
  /// In en, this message translates to:
  /// **'R'**
  String get defaultRowerInitial;

  /// Dashboard header greeting for the active rower
  ///
  /// In en, this message translates to:
  /// **'COMMAND DECK • {displayName}'**
  String dashboardGreeting(String displayName);

  /// Subtitle below the dashboard greeting
  ///
  /// In en, this message translates to:
  /// **'READY FOR LAUNCH'**
  String get dashboardSubtitle;

  /// Primary dummy button to launch gamified rowing mode
  ///
  /// In en, this message translates to:
  /// **'START GAME'**
  String get startGameButton;

  /// Secondary dummy button to launch open free-row mode
  ///
  /// In en, this message translates to:
  /// **'FREE ROW'**
  String get freeRowButton;

  /// Snackbar message when tapping the dummy Start Game button
  ///
  /// In en, this message translates to:
  /// **'Game mode launching soon — connect your rower to play.'**
  String get startGameComingSoon;

  /// Snackbar message when tapping the dummy Free Row button
  ///
  /// In en, this message translates to:
  /// **'Free Row mode launching soon — telemetry deck standing by.'**
  String get freeRowComingSoon;

  /// Section title for today's workout plans card
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S PLANS'**
  String get todaysPlansTitle;

  /// Empty state copy when no daily plans exist
  ///
  /// In en, this message translates to:
  /// **'No plans scheduled for today.'**
  String get noPlansToday;

  /// Compact distance and duration target for a daily plan item
  ///
  /// In en, this message translates to:
  /// **'{distance}m • {minutes} min'**
  String planTargetSummary(int distance, int minutes);

  /// Section title for active rowing goals
  ///
  /// In en, this message translates to:
  /// **'ACTIVE GOALS'**
  String get activeGoalsTitle;

  /// Section title for the recent workouts multi-metric graph
  ///
  /// In en, this message translates to:
  /// **'7-DAY TELEMETRY'**
  String get recentWorkoutsTitle;

  /// Legend label for distance per day on the graph
  ///
  /// In en, this message translates to:
  /// **'DISTANCE (M)'**
  String get metricDistanceLabel;

  /// Legend label for calories burned per day on the graph
  ///
  /// In en, this message translates to:
  /// **'CALORIES (KCAL)'**
  String get metricCaloriesLabel;

  /// Legend label for active minutes per day on the graph
  ///
  /// In en, this message translates to:
  /// **'ACTIVE (MIN)'**
  String get metricDurationLabel;

  /// Formatted total distance stat in meters
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String totalDistanceStat(int meters);

  /// Formatted total calories stat
  ///
  /// In en, this message translates to:
  /// **'{calories} kcal'**
  String totalCaloriesStat(int calories);

  /// Formatted total active minutes stat
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String totalDurationStat(int minutes);

  /// Progress text for a distance goal
  ///
  /// In en, this message translates to:
  /// **'{current} / {target} m'**
  String goalProgressMeters(int current, int target);

  /// Progress text for a calories goal
  ///
  /// In en, this message translates to:
  /// **'{current} / {target} kcal'**
  String goalProgressCalories(int current, int target);

  /// Generic progress text for a goal
  ///
  /// In en, this message translates to:
  /// **'{current} / {target}'**
  String goalProgressGeneric(int current, int target);

  /// Error message shown when dashboard fails to load
  ///
  /// In en, this message translates to:
  /// **'Unable to load dashboard telemetry.'**
  String get dashboardLoadError;

  /// Retry button label
  ///
  /// In en, this message translates to:
  /// **'RETRY'**
  String get retryButton;

  /// Title for the Free Row telemetry screen
  ///
  /// In en, this message translates to:
  /// **'FREE ROW'**
  String get freeRowTitle;

  /// Subtitle on the Free Row screen
  ///
  /// In en, this message translates to:
  /// **'LIVE S4 TELEMETRY & SERIAL TESTBED'**
  String get freeRowSubtitle;

  /// Status label when rower is connected
  ///
  /// In en, this message translates to:
  /// **'CONNECTED'**
  String get rowerStatusConnected;

  /// Status label when rower is connecting
  ///
  /// In en, this message translates to:
  /// **'CONNECTING'**
  String get rowerStatusConnecting;

  /// Status label when scanning for USB devices
  ///
  /// In en, this message translates to:
  /// **'SCANNING'**
  String get rowerStatusScanning;

  /// Status label when rower is disconnected
  ///
  /// In en, this message translates to:
  /// **'DISCONNECTED'**
  String get rowerStatusDisconnected;

  /// Status label when USB host permission was denied
  ///
  /// In en, this message translates to:
  /// **'USB PERMISSION DENIED'**
  String get rowerStatusPermissionDenied;

  /// Status label when rower connection fails
  ///
  /// In en, this message translates to:
  /// **'CONNECTION ERROR'**
  String get rowerStatusError;

  /// Short badge indicating mock simulator mode
  ///
  /// In en, this message translates to:
  /// **'SIM'**
  String get rowerMockBadge;

  /// Button to open the rower device picker
  ///
  /// In en, this message translates to:
  /// **'CONNECT ROWER'**
  String get rowerConnectAction;

  /// Button to disconnect active rower
  ///
  /// In en, this message translates to:
  /// **'DISCONNECT'**
  String get rowerDisconnectAction;

  /// Button to reset the current rowing session
  ///
  /// In en, this message translates to:
  /// **'RESET'**
  String get rowerResetSessionAction;

  /// Title of the USB device picker bottom sheet
  ///
  /// In en, this message translates to:
  /// **'SELECT ROWER SOURCE'**
  String get rowerDevicePickerTitle;

  /// Button to scan for attached USB serial devices
  ///
  /// In en, this message translates to:
  /// **'SCAN USB'**
  String get rowerScanUsbButton;

  /// Button to connect to the deterministic mock simulator
  ///
  /// In en, this message translates to:
  /// **'USE MOCK SIMULATOR'**
  String get rowerUseMockButton;

  /// Empty state when no USB serial devices are found
  ///
  /// In en, this message translates to:
  /// **'No USB serial devices detected. Plug in the WaterRower S4 via USB OTG and tap SCAN USB, or use the Mock Simulator.'**
  String get rowerNoUsbDevices;

  /// Hex vendor and product IDs for a USB device
  ///
  /// In en, this message translates to:
  /// **'VID: {vid}  PID: {pid}'**
  String rowerUsbIdsLabel(String vid, String pid);

  /// Failure message when no USB devices are found
  ///
  /// In en, this message translates to:
  /// **'No USB serial devices found.'**
  String get rowerFailureNoDevices;

  /// Failure message when USB permission is denied
  ///
  /// In en, this message translates to:
  /// **'USB permission denied. Reconnect cable and accept the prompt.'**
  String get rowerFailurePermissionDenied;

  /// Failure message when opening the USB serial port fails
  ///
  /// In en, this message translates to:
  /// **'Could not open USB serial port.'**
  String get rowerFailurePortOpen;

  /// Failure message when the USB cable is unplugged
  ///
  /// In en, this message translates to:
  /// **'USB cable detached.'**
  String get rowerFailureDetached;

  /// Failure message when USB Host is not supported on current OS
  ///
  /// In en, this message translates to:
  /// **'Physical USB Host requires Android. Use Mock Simulator here.'**
  String get rowerFailureUnsupported;

  /// Generic USB serial failure message
  ///
  /// In en, this message translates to:
  /// **'Unexpected USB serial error.'**
  String get rowerFailureUnexpected;

  /// Label for 500m split pace
  ///
  /// In en, this message translates to:
  /// **'/500M SPLIT'**
  String get metricSplit500m;

  /// Label for strokes per minute
  ///
  /// In en, this message translates to:
  /// **'STROKE RATE'**
  String get metricStrokeRate;

  /// Unit for strokes per minute
  ///
  /// In en, this message translates to:
  /// **'SPM'**
  String get metricSpmUnit;

  /// Label for total distance
  ///
  /// In en, this message translates to:
  /// **'DISTANCE'**
  String get metricDistance;

  /// Unit for meters
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get metricMetersUnit;

  /// Label for elapsed workout time
  ///
  /// In en, this message translates to:
  /// **'ELAPSED'**
  String get metricElapsed;

  /// Label for instantaneous watts
  ///
  /// In en, this message translates to:
  /// **'POWER'**
  String get metricWatts;

  /// Unit for watts
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get metricWattsUnit;

  /// Label for calories burned
  ///
  /// In en, this message translates to:
  /// **'CALORIES'**
  String get metricCalories;

  /// Unit for kilocalories
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get metricKcalUnit;

  /// Label for total stroke count
  ///
  /// In en, this message translates to:
  /// **'STROKES'**
  String get metricTotalStrokes;

  /// Label for boat speed
  ///
  /// In en, this message translates to:
  /// **'SPEED'**
  String get metricSpeed;

  /// Unit for meters per second
  ///
  /// In en, this message translates to:
  /// **'m/s'**
  String get metricSpeedUnit;

  /// Label for heart rate
  ///
  /// In en, this message translates to:
  /// **'HEART RATE'**
  String get metricHeartRate;

  /// Unit for beats per minute
  ///
  /// In en, this message translates to:
  /// **'BPM'**
  String get metricBpmUnit;

  /// Stroke phase label during drive
  ///
  /// In en, this message translates to:
  /// **'DRIVE'**
  String get strokePhaseDrive;

  /// Stroke phase label during recovery
  ///
  /// In en, this message translates to:
  /// **'RECOVERY'**
  String get strokePhaseRecovery;

  /// Stroke phase label when idle
  ///
  /// In en, this message translates to:
  /// **'IDLE'**
  String get strokePhaseIdle;

  /// Title for the collapsible raw USB serial log panel
  ///
  /// In en, this message translates to:
  /// **'RAW SERIAL LOG'**
  String get serialMonitorTitle;

  /// Button to clear the raw serial log
  ///
  /// In en, this message translates to:
  /// **'CLEAR'**
  String get serialMonitorClear;

  /// Count of parsed serial frames
  ///
  /// In en, this message translates to:
  /// **'{count} FRAMES'**
  String serialMonitorFramesCount(int count);

  /// Empty state for the raw serial log
  ///
  /// In en, this message translates to:
  /// **'Waiting for USB Serial frames (TX/RX)...'**
  String get serialMonitorEmpty;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
