// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Revun';

  @override
  String get save => '保存';

  @override
  String get cancel => 'キャンセル';

  @override
  String get next => '次へ';

  @override
  String get skip => 'スキップ';

  @override
  String get done => '完了';

  @override
  String get continueButton => '続ける';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  @override
  String get retry => '再試行';

  @override
  String get search => '検索';

  @override
  String get searchHere => 'ここで検索';

  @override
  String get loading => '読み込み中...';

  @override
  String get somethingWentWrong => '問題が発生しました';

  @override
  String get chooseLanguageTitle => '言語を選択';

  @override
  String get choosePreferredLanguageTitle => '希望の言語を選択';

  @override
  String get chooseLanguageSubtitle =>
      '言語を選択すると、Revun はチャット、ヘルプ、リスティングを更新し、自宅にいるような感覚になります。';

  @override
  String get yourSelection => 'あなたの選択';

  @override
  String get allLanguages => 'すべての言語';
}
