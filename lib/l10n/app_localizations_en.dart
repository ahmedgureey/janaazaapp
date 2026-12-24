// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Hage Janaazo';

  @override
  String get appTagline => 'Step-by-step funeral guidance';

  @override
  String get navGuide => 'Guide';

  @override
  String get navDuas => 'Duas';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeGreeting => 'Assalamu alaikum';

  @override
  String get homeSections => 'Choose the section you need';

  @override
  String get categoryGhuslTitle => 'Washing (Ghusl)';

  @override
  String get categoryGhuslSubtitle => 'How to wash the deceased';

  @override
  String get categoryKafanTitle => 'Shrouding (Kafan)';

  @override
  String get categoryKafanSubtitle => 'How to shroud the deceased';

  @override
  String get categoryJanazahTitle => 'Funeral prayer';

  @override
  String get categoryJanazahSubtitle => 'How to pray over the deceased';

  @override
  String get categoryBurialTitle => 'Burial';

  @override
  String get categoryBurialSubtitle => 'How to bury the deceased';

  @override
  String stepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String stepsCountRange(int min, int max) {
    return '$min–$max steps';
  }

  @override
  String get genderSheetTitle => 'Is the deceased a man or a woman?';

  @override
  String get genderMale => 'Man';

  @override
  String get genderFemale => 'Woman';

  @override
  String stepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get start => 'Start';

  @override
  String get next => 'Next';

  @override
  String get previous => 'Previous';

  @override
  String get finish => 'Finish';

  @override
  String get close => 'Close';

  @override
  String get source => 'Source';

  @override
  String get references => 'References';

  @override
  String get referencesEmpty =>
      'References will be added once the content is approved.';

  @override
  String get contentPendingTitle => 'Content under review';

  @override
  String get contentPendingBody =>
      'Guidance for this section will be added once approved by scholars.';

  @override
  String get draftBadge => 'Draft · not approved';

  @override
  String get illustration => 'Illustration';

  @override
  String get duasTitle => 'Duas';

  @override
  String get duasIntro => 'Supplications for the funeral and burial.';

  @override
  String get duaContextAtDeath => 'At the time of death';

  @override
  String get duaContextJanazahPrayer => 'Funeral prayer';

  @override
  String get duaContextBurial => 'At burial';

  @override
  String get duaContextAfterBurial => 'After burial';

  @override
  String get duaContextCondolence => 'Condolence for the family';

  @override
  String get duaMeaning => 'Meaning';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSepia => 'Sepia';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get textSizePreview => 'Text will appear at this size.';

  @override
  String get settingsInformation => 'Information';

  @override
  String get about => 'About';

  @override
  String get aboutBody =>
      'Hage Janaazo is a free guide that helps families and volunteers prepare a funeral, step by step.';

  @override
  String get disclaimerTitle => 'Disclaimer';

  @override
  String get disclaimerBody =>
      'This app is a general guide. For specific situations, consult a scholar or imam you trust.';

  @override
  String get privacyNote => 'Works with or without internet.';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get categoryPreparationTitle => 'At the time of death';

  @override
  String get categoryPreparationSubtitle => 'What to do first';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusPending => 'Pending verification';

  @override
  String get statusVerified => 'Verified · not approved';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get classFardKifayah => 'Communal obligation';

  @override
  String get classWajib => 'Obligatory';

  @override
  String get classSunnah => 'Sunnah';

  @override
  String get classMustahabb => 'Recommended';

  @override
  String get classMubah => 'Permissible';

  @override
  String get classMakruh => 'Disliked';

  @override
  String get classHaram => 'Prohibited';

  @override
  String get authQuran => 'Qur\'an';

  @override
  String get authSahih => 'Sahih';

  @override
  String get authHasan => 'Hasan';

  @override
  String get authDaif => 'Weak (da\'if)';

  @override
  String get authAthar => 'Athar';

  @override
  String get originalText => 'Original text';

  @override
  String get differencesTitle => 'Differences of scholarly opinion';

  @override
  String get schoolHanafi => 'Hanafi';

  @override
  String get schoolMaliki => 'Maliki';

  @override
  String get schoolShafii => 'Shafi\'i';

  @override
  String get schoolHanbali => 'Hanbali';

  @override
  String get schoolMajority => 'Majority of scholars';

  @override
  String get schoolOther => 'Other view';

  @override
  String get duaContextVisitingGraves => 'Visiting graves';

  @override
  String contentVersion(String version) {
    return 'Content version $version';
  }

  @override
  String get updatesTitle => 'Content updates';

  @override
  String get updatesAuto => 'Automatic updates';

  @override
  String get updatesAutoHint => 'Checks once a day when online.';

  @override
  String get updatesCheck => 'Check now';

  @override
  String get updatesClear => 'Clear status';

  @override
  String get updatesChecking => 'Checking…';

  @override
  String get updatesLastSuccess => 'Last successful update';

  @override
  String get updatesNever => 'Never';

  @override
  String get originBundled => 'built in';

  @override
  String get originDownloaded => 'downloaded';

  @override
  String get syncUpToDate => 'Your content is up to date.';

  @override
  String get syncUpdated => 'New content was downloaded and applied.';

  @override
  String get syncPending =>
      'New content is ready and will be used the next time the app opens.';

  @override
  String get syncOffline =>
      'No connection. The current content is still in use.';

  @override
  String get syncServerError =>
      'The update service is unavailable. Try again later.';

  @override
  String get syncRejected =>
      'The update failed verification and was not applied. Your content is unchanged.';

  @override
  String get syncNotConfigured =>
      'Online updates are not set up. All content is built into the app and works offline.';

  @override
  String get relatedDuas => 'Related duas';

  @override
  String get nextStage => 'Next stage';

  @override
  String get duasGenderMen => 'Man';

  @override
  String get duasGenderWomen => 'Woman';

  @override
  String get ifWoman => 'If the deceased is a woman';

  @override
  String get ifMan => 'If the deceased is a man';

  @override
  String get genderDifferencesTitle => 'Differences for men and women';

  @override
  String genderDifferencesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count differences',
      one: '1 difference',
    );
    return '$_temp0';
  }

  @override
  String get genderOnlyWomen => 'None (women only)';

  @override
  String get genderOnlyMen => 'None (men only)';

  @override
  String get homeAyahMeaning => 'Every soul will taste death.';

  @override
  String get homeAyahRef => 'Aal Imran 3:185';

  @override
  String get evidenceQuran => 'Evidence from the Qur\'an';

  @override
  String get evidenceHadith => 'Evidence from the hadith';

  @override
  String get evidenceAthar => 'Evidence (a saying of the early scholars)';

  @override
  String refHadith(String number) {
    return 'Hadith $number';
  }

  @override
  String refVerse(String number) {
    return 'Verse $number';
  }

  @override
  String get contactTitle => 'Contact';

  @override
  String get contactWhatsApp => 'WhatsApp';

  @override
  String get contactOpenFailed =>
      'Could not open it. Please dial the number yourself.';

  @override
  String get contactEmail => 'Email';

  @override
  String get updateRequiredTitle => 'Update needed';

  @override
  String get updateRequiredBody =>
      'A new version of Hage Janaazo is available. Please update to keep using the app.';

  @override
  String get updateNow => 'Update';

  @override
  String get updateOpenFailed =>
      'Could not open the store. Search for Hage Janaazo in the Play Store or App Store.';

  @override
  String get updateAvailableTitle => 'New version available';

  @override
  String get updateAvailableBody =>
      'Update Hage Janaazo to get the latest version.';

  @override
  String get updateLater => 'Not now';
}
