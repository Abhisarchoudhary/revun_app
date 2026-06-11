// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Revun';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get next => 'Suivant';

  @override
  String get skip => 'Passer';

  @override
  String get done => 'Terminé';

  @override
  String get continueButton => 'Continuer';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get retry => 'Réessayer';

  @override
  String get search => 'Rechercher';

  @override
  String get searchHere => 'Rechercher ici';

  @override
  String get loading => 'Chargement...';

  @override
  String get somethingWentWrong => 'Une erreur s\'est produite';

  @override
  String get chooseLanguageTitle => 'Choisir la langue';

  @override
  String get choosePreferredLanguageTitle => 'Choisissez votre langue préférée';

  @override
  String get chooseLanguageSubtitle =>
      'Sélectionnez votre langue et Revun mettra à jour le chat, l\'aide et les annonces pour que vous vous sentiez comme chez vous.';

  @override
  String get yourSelection => 'Votre sélection';

  @override
  String get allLanguages => 'Toutes les langues';
}
