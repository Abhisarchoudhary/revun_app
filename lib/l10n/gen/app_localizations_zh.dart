// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Revun';

  @override
  String get save => '保存';

  @override
  String get cancel => '取消';

  @override
  String get next => '下一步';

  @override
  String get skip => '跳过';

  @override
  String get done => '完成';

  @override
  String get continueButton => '继续';

  @override
  String get ok => '确定';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get retry => '重试';

  @override
  String get search => '搜索';

  @override
  String get searchHere => '在此搜索';

  @override
  String get loading => '加载中...';

  @override
  String get somethingWentWrong => '出了点问题';

  @override
  String get chooseLanguageTitle => '选择语言';

  @override
  String get choosePreferredLanguageTitle => '选择首选语言';

  @override
  String get chooseLanguageSubtitle => '选择您的语言，Revun 将更新聊天、帮助和房源，让您感觉宾至如归。';

  @override
  String get yourSelection => '您的选择';

  @override
  String get allLanguages => '所有语言';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appName => 'Revun';

  @override
  String get save => '儲存';

  @override
  String get cancel => '取消';

  @override
  String get next => '下一步';

  @override
  String get skip => '略過';

  @override
  String get done => '完成';

  @override
  String get continueButton => '繼續';

  @override
  String get ok => '確定';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get retry => '重試';

  @override
  String get search => '搜尋';

  @override
  String get searchHere => '在此搜尋';

  @override
  String get loading => '載入中...';

  @override
  String get somethingWentWrong => '發生錯誤';

  @override
  String get chooseLanguageTitle => '選擇語言';

  @override
  String get choosePreferredLanguageTitle => '選擇偏好語言';

  @override
  String get chooseLanguageSubtitle => '選擇您的語言，Revun 將更新聊天、說明和房源，讓您賓至如歸。';

  @override
  String get yourSelection => '您的選擇';

  @override
  String get allLanguages => '所有語言';
}
