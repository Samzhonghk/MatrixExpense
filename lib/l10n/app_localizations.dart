import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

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
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Matrix Expense'**
  String get appTitle;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the Real World.'**
  String get welcomeMessage;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @uploadData.
  ///
  /// In en, this message translates to:
  /// **'UPLOAD DATA'**
  String get uploadData;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'PROCESSING...'**
  String get processing;

  /// No description provided for @uploadToMainframe.
  ///
  /// In en, this message translates to:
  /// **'UPLOAD TO MAINFRAME'**
  String get uploadToMainframe;

  /// No description provided for @describeTransaction.
  ///
  /// In en, this message translates to:
  /// **'Describe your transaction naturally.\nExample: \"Lunch at Burger King for \$15 yesterday\"'**
  String get describeTransaction;

  /// No description provided for @enterTransactionData.
  ///
  /// In en, this message translates to:
  /// **'Enter transaction data...'**
  String get enterTransactionData;

  /// No description provided for @systemAccess.
  ///
  /// In en, this message translates to:
  /// **'SYSTEM ACCESS'**
  String get systemAccess;

  /// No description provided for @identityEmail.
  ///
  /// In en, this message translates to:
  /// **'IDENTITY (EMAIL)'**
  String get identityEmail;

  /// No description provided for @accessCodePassword.
  ///
  /// In en, this message translates to:
  /// **'ACCESS CODE (PASSWORD)'**
  String get accessCodePassword;

  /// No description provided for @jackIn.
  ///
  /// In en, this message translates to:
  /// **'JACK IN'**
  String get jackIn;

  /// No description provided for @newConstruct.
  ///
  /// In en, this message translates to:
  /// **'NEW CONSTRUCT? INITIALIZE HERE'**
  String get newConstruct;

  /// No description provided for @initializeConstruct.
  ///
  /// In en, this message translates to:
  /// **'INITIALIZE CONSTRUCT'**
  String get initializeConstruct;

  /// No description provided for @initialize.
  ///
  /// In en, this message translates to:
  /// **'INITIALIZE'**
  String get initialize;

  /// No description provided for @alreadyConnected.
  ///
  /// In en, this message translates to:
  /// **'ALREADY CONNECTED? JACK IN'**
  String get alreadyConnected;

  /// No description provided for @upgradeConstruct.
  ///
  /// In en, this message translates to:
  /// **'UPGRADE CONSTRUCT'**
  String get upgradeConstruct;

  /// No description provided for @unlockPotential.
  ///
  /// In en, this message translates to:
  /// **'UNLOCK FULL POTENTIAL'**
  String get unlockPotential;

  /// No description provided for @upgradeBenefits.
  ///
  /// In en, this message translates to:
  /// **'• Unlimited AI Transactions\n• Voice Command Access\n• Advanced Analytics\n• Priority Support'**
  String get upgradeBenefits;

  /// No description provided for @statusUnlocked.
  ///
  /// In en, this message translates to:
  /// **'STATUS: UNLOCKED'**
  String get statusUnlocked;

  /// No description provided for @upgradePrice.
  ///
  /// In en, this message translates to:
  /// **'UPGRADE - \$4.99/MO'**
  String get upgradePrice;

  /// No description provided for @limitReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'LIMIT REACHED'**
  String get limitReachedTitle;

  /// No description provided for @limitReachedMessage.
  ///
  /// In en, this message translates to:
  /// **'Free constructs are limited to 30 entries. Upgrade to unlock full potential.'**
  String get limitReachedMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get cancel;

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'UPGRADE'**
  String get upgrade;

  /// No description provided for @noDataFound.
  ///
  /// In en, this message translates to:
  /// **'NO DATA FOUND IN THE MATRIX'**
  String get noDataFound;

  /// No description provided for @systemError.
  ///
  /// In en, this message translates to:
  /// **'SYSTEM ERROR: {error}'**
  String systemError(String error);

  /// No description provided for @pressToStartVoice.
  ///
  /// In en, this message translates to:
  /// **'Press button to start voice tracking'**
  String get pressToStartVoice;

  /// No description provided for @initFailed.
  ///
  /// In en, this message translates to:
  /// **'Initialization failed: {error}'**
  String initFailed(String error);

  /// No description provided for @restartApp.
  ///
  /// In en, this message translates to:
  /// **'Please restart app completely (Hot Restart caused service lock)'**
  String get restartApp;

  /// No description provided for @voiceInput.
  ///
  /// In en, this message translates to:
  /// **'Voice Input'**
  String get voiceInput;

  /// No description provided for @textInput.
  ///
  /// In en, this message translates to:
  /// **'Text Input'**
  String get textInput;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @performanceMode.
  ///
  /// In en, this message translates to:
  /// **'Performance Mode'**
  String get performanceMode;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @autoBackup.
  ///
  /// In en, this message translates to:
  /// **'Auto Backup'**
  String get autoBackup;

  /// No description provided for @biometrics.
  ///
  /// In en, this message translates to:
  /// **'Biometrics'**
  String get biometrics;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get success;

  /// No description provided for @subtitle.
  ///
  /// In en, this message translates to:
  /// **'AI Smart Expense System'**
  String get subtitle;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @monthlyExpense.
  ///
  /// In en, this message translates to:
  /// **'Monthly Expense'**
  String get monthlyExpense;

  /// No description provided for @billCount.
  ///
  /// In en, this message translates to:
  /// **'Bill Count'**
  String get billCount;

  /// No description provided for @freeVersion.
  ///
  /// In en, this message translates to:
  /// **'Free Version'**
  String get freeVersion;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutTitle;

  /// No description provided for @logoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutMessage;

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get confirmLogout;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get navBills;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @aiAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Financial Analysis'**
  String get aiAnalysisTitle;

  /// No description provided for @clickToRefresh.
  ///
  /// In en, this message translates to:
  /// **'Click refresh button to generate report'**
  String get clickToRefresh;

  /// No description provided for @noDataAnalysis.
  ///
  /// In en, this message translates to:
  /// **'No data available for analysis'**
  String get noDataAnalysis;

  /// No description provided for @noBills.
  ///
  /// In en, this message translates to:
  /// **'No bills'**
  String get noBills;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @nickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nickname;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @subscriptionStatus.
  ///
  /// In en, this message translates to:
  /// **'Subscription Status'**
  String get subscriptionStatus;

  /// No description provided for @premiumMember.
  ///
  /// In en, this message translates to:
  /// **'Premium Member'**
  String get premiumMember;

  /// No description provided for @freeUser.
  ///
  /// In en, this message translates to:
  /// **'Free User'**
  String get freeUser;

  /// No description provided for @upgradeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Successful!'**
  String get upgradeSuccess;

  /// No description provided for @upgradeMembership.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Membership'**
  String get upgradeMembership;

  /// No description provided for @changeNickname.
  ///
  /// In en, this message translates to:
  /// **'Change nickname'**
  String get changeNickname;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @healthScore.
  ///
  /// In en, this message translates to:
  /// **'Health Score'**
  String get healthScore;

  /// No description provided for @spendingTrends.
  ///
  /// In en, this message translates to:
  /// **'Spending Trends'**
  String get spendingTrends;

  /// No description provided for @financialAdvice.
  ///
  /// In en, this message translates to:
  /// **'Financial Advice'**
  String get financialAdvice;

  /// No description provided for @wealthGuidance.
  ///
  /// In en, this message translates to:
  /// **'Wealth Guidance'**
  String get wealthGuidance;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'User Login'**
  String get loginTitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Account'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login Now'**
  String get loginButton;

  /// No description provided for @googleLogin.
  ///
  /// In en, this message translates to:
  /// **'Google Login'**
  String get googleLogin;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'No account? '**
  String get noAccount;

  /// No description provided for @registerLink.
  ///
  /// In en, this message translates to:
  /// **'Register Now'**
  String get registerLink;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'User Register'**
  String get registerTitle;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set Password'**
  String get setPassword;

  /// No description provided for @googleLoginRegister.
  ///
  /// In en, this message translates to:
  /// **'Google Register/Login'**
  String get googleLoginRegister;

  /// No description provided for @hasAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get hasAccount;

  /// No description provided for @loginLink.
  ///
  /// In en, this message translates to:
  /// **'Login Now'**
  String get loginLink;

  /// No description provided for @inputRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter {label}'**
  String inputRequired(Object label);

  /// No description provided for @passwordLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordLength;

  /// No description provided for @registerSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration successful, please check your email'**
  String get registerSuccess;

  /// No description provided for @registrationDate.
  ///
  /// In en, this message translates to:
  /// **'Registration Date: {date}'**
  String registrationDate(String date);

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @downgradeMembership.
  ///
  /// In en, this message translates to:
  /// **'Downgrade to Free'**
  String get downgradeMembership;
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
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
