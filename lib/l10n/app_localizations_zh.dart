// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '快帐';

  @override
  String get welcomeMessage => '欢迎来到真实世界。';

  @override
  String get addExpense => '记一笔';

  @override
  String get uploadData => '上传数据';

  @override
  String get processing => '处理中...';

  @override
  String get uploadToMainframe => '上传至主机';

  @override
  String get describeTransaction => '请自然地描述您的交易。\n例如：“昨天在汉堡王吃了15美元”';

  @override
  String get enterTransactionData => '输入交易数据...';

  @override
  String get systemAccess => '系统接入';

  @override
  String get identityEmail => '身份 (邮箱)';

  @override
  String get accessCodePassword => '访问代码 (密码)';

  @override
  String get jackIn => '接入 (登录)';

  @override
  String get newConstruct => '新构造体？在此初始化';

  @override
  String get initializeConstruct => '初始化构造体';

  @override
  String get initialize => '初始化 (注册)';

  @override
  String get alreadyConnected => '已连接？接入';

  @override
  String get upgradeConstruct => '升级构造体';

  @override
  String get unlockPotential => '解锁全部潜能';

  @override
  String get upgradeBenefits => '• 无限 AI 交易记录\n• 语音指令访问\n• 高级分析\n• 优先支持';

  @override
  String get statusUnlocked => '状态：已解锁';

  @override
  String get upgradePrice => '升级 - \$4.99/月';

  @override
  String get limitReachedTitle => '达到限制';

  @override
  String get limitReachedMessage => '免费构造体仅限 30 条记录。升级以解锁全部潜能。';

  @override
  String get cancel => '取消';

  @override
  String get upgrade => '升级';

  @override
  String get noDataFound => '矩阵中未发现数据';

  @override
  String systemError(String error) {
    return '系统错误：$error';
  }

  @override
  String get pressToStartVoice => '点击按钮开始语音记账';

  @override
  String initFailed(String error) {
    return '初始化失败: $error';
  }

  @override
  String get restartApp => '请完全重启应用 (Hot Restart导致服务占用)';

  @override
  String get voiceInput => '语音输入';

  @override
  String get textInput => '文本输入';

  @override
  String get settings => '设置';

  @override
  String get performanceMode => '性能模式';

  @override
  String get pushNotifications => '推送通知';

  @override
  String get autoBackup => '自动备份';

  @override
  String get biometrics => '生物识别';

  @override
  String get language => '语言';

  @override
  String get success => '记账成功！';

  @override
  String get subtitle => 'AI智能记账系统';

  @override
  String get welcomeBack => '欢迎回来';

  @override
  String get monthlyExpense => '本月支出';

  @override
  String get billCount => '账单数量';

  @override
  String get freeVersion => '免费版';

  @override
  String get logoutTitle => '退出登录';

  @override
  String get logoutMessage => '确定要退出当前账号吗？';

  @override
  String get confirmLogout => '退出';

  @override
  String get navHome => '主页';

  @override
  String get navBills => '账单';

  @override
  String get navStats => '统计';

  @override
  String get navSettings => '设置';

  @override
  String get aiAnalysisTitle => 'AI 财务分析';

  @override
  String get clickToRefresh => '点击右上角刷新按钮生成分析报告';

  @override
  String get noDataAnalysis => '暂无数据，无法分析';

  @override
  String get noBills => '暂无账单';

  @override
  String get editProfile => '修改个人信息';

  @override
  String get nickname => '昵称';

  @override
  String get save => '保存';

  @override
  String get subscriptionStatus => '订阅状态';

  @override
  String get premiumMember => '高级会员';

  @override
  String get freeUser => '免费用户';

  @override
  String get upgradeSuccess => '升级成功！';

  @override
  String get upgradeMembership => '升级会员';

  @override
  String get changeNickname => '修改昵称';

  @override
  String get logout => '退出登录';

  @override
  String get healthScore => '健康评分';

  @override
  String get spendingTrends => '消费趋势';

  @override
  String get financialAdvice => '理财建议';

  @override
  String get wealthGuidance => '财富指导';

  @override
  String get loginTitle => '用户登录';

  @override
  String get emailLabel => '邮箱账号';

  @override
  String get passwordLabel => '登录密码';

  @override
  String get loginButton => '立即登录';

  @override
  String get googleLogin => 'Google 登录';

  @override
  String get noAccount => '还没有账号？ ';

  @override
  String get registerLink => '立即注册';

  @override
  String get registerTitle => '用户注册';

  @override
  String get setPassword => '设置密码';

  @override
  String get googleLoginRegister => 'Google 注册/登录';

  @override
  String get hasAccount => '已有账号？ ';

  @override
  String get loginLink => '立即登录';

  @override
  String inputRequired(Object label) {
    return '请输入$label';
  }

  @override
  String get passwordLength => '密码长度至少6位';

  @override
  String get registerSuccess => '注册成功，请查收验证邮件';

  @override
  String registrationDate(String date) {
    return '注册时间: $date';
  }

  @override
  String get verified => '已验证';

  @override
  String get downgradeMembership => '降级为免费版';
}
