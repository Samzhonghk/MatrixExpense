// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Matrix Expense';

  @override
  String get welcomeMessage => 'Welcome to the Real World.';

  @override
  String get addExpense => 'Add Expense';

  @override
  String get uploadData => 'UPLOAD DATA';

  @override
  String get processing => 'PROCESSING...';

  @override
  String get uploadToMainframe => 'UPLOAD TO MAINFRAME';

  @override
  String get describeTransaction =>
      'Describe your transaction naturally.\nExample: \"Lunch at Burger King for \$15 yesterday\"';

  @override
  String get enterTransactionData => 'Enter transaction data...';

  @override
  String get systemAccess => 'SYSTEM ACCESS';

  @override
  String get identityEmail => 'IDENTITY (EMAIL)';

  @override
  String get accessCodePassword => 'ACCESS CODE (PASSWORD)';

  @override
  String get jackIn => 'JACK IN';

  @override
  String get newConstruct => 'NEW CONSTRUCT? INITIALIZE HERE';

  @override
  String get initializeConstruct => 'INITIALIZE CONSTRUCT';

  @override
  String get initialize => 'INITIALIZE';

  @override
  String get alreadyConnected => 'ALREADY CONNECTED? JACK IN';

  @override
  String get upgradeConstruct => 'UPGRADE CONSTRUCT';

  @override
  String get unlockPotential => 'UNLOCK FULL POTENTIAL';

  @override
  String get upgradeBenefits =>
      '• Unlimited AI Transactions\n• Voice Command Access\n• Advanced Analytics\n• Priority Support';

  @override
  String get statusUnlocked => 'STATUS: UNLOCKED';

  @override
  String get upgradePrice => 'UPGRADE - \$4.99/MO';

  @override
  String get limitReachedTitle => 'LIMIT REACHED';

  @override
  String get limitReachedMessage =>
      'Free constructs are limited to 30 entries. Upgrade to unlock full potential.';

  @override
  String get cancel => 'CANCEL';

  @override
  String get upgrade => 'UPGRADE';

  @override
  String get noDataFound => 'NO DATA FOUND IN THE MATRIX';

  @override
  String systemError(String error) {
    return 'SYSTEM ERROR: $error';
  }

  @override
  String get pressToStartVoice => 'Press button to start voice tracking';

  @override
  String initFailed(String error) {
    return 'Initialization failed: $error';
  }

  @override
  String get restartApp =>
      'Please restart app completely (Hot Restart caused service lock)';

  @override
  String get voiceInput => 'Voice Input';

  @override
  String get textInput => 'Text Input';

  @override
  String get settings => 'Settings';

  @override
  String get performanceMode => 'Performance Mode';

  @override
  String get pushNotifications => 'Push Notifications';

  @override
  String get autoBackup => 'Auto Backup';

  @override
  String get biometrics => 'Biometrics';

  @override
  String get language => 'Language';

  @override
  String get success => 'Success!';

  @override
  String get subtitle => 'AI Smart Expense System';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get monthlyExpense => 'Monthly Expense';

  @override
  String get billCount => 'Bill Count';

  @override
  String get freeVersion => 'Free Version';

  @override
  String get logoutTitle => 'Logout';

  @override
  String get logoutMessage => 'Are you sure you want to logout?';

  @override
  String get confirmLogout => 'Logout';

  @override
  String get navHome => 'Home';

  @override
  String get navBills => 'Bills';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get aiAnalysisTitle => 'AI Financial Analysis';

  @override
  String get clickToRefresh => 'Click refresh button to generate report';

  @override
  String get noDataAnalysis => 'No data available for analysis';

  @override
  String get noBills => 'No bills';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get nickname => 'Nickname';

  @override
  String get save => 'Save';

  @override
  String get subscriptionStatus => 'Subscription Status';

  @override
  String get premiumMember => 'Premium Member';

  @override
  String get freeUser => 'Free User';

  @override
  String get upgradeSuccess => 'Upgrade Successful!';

  @override
  String get upgradeMembership => 'Upgrade Membership';

  @override
  String get changeNickname => 'Change nickname';

  @override
  String get logout => 'Logout';

  @override
  String get healthScore => 'Health Score';

  @override
  String get spendingTrends => 'Spending Trends';

  @override
  String get financialAdvice => 'Financial Advice';

  @override
  String get wealthGuidance => 'Wealth Guidance';

  @override
  String get loginTitle => 'User Login';

  @override
  String get emailLabel => 'Email Account';

  @override
  String get passwordLabel => 'Password';

  @override
  String get loginButton => 'Login Now';

  @override
  String get googleLogin => 'Google Login';

  @override
  String get noAccount => 'No account? ';

  @override
  String get registerLink => 'Register Now';

  @override
  String get registerTitle => 'User Register';

  @override
  String get setPassword => 'Set Password';

  @override
  String get googleLoginRegister => 'Google Register/Login';

  @override
  String get hasAccount => 'Already have an account? ';

  @override
  String get loginLink => 'Login Now';

  @override
  String inputRequired(Object label) {
    return 'Please enter $label';
  }

  @override
  String get passwordLength => 'Password must be at least 6 characters';

  @override
  String get registerSuccess =>
      'Registration successful, please check your email';

  @override
  String registrationDate(String date) {
    return 'Registration Date: $date';
  }

  @override
  String get verified => 'Verified';

  @override
  String get downgradeMembership => 'Downgrade to Free';
}
