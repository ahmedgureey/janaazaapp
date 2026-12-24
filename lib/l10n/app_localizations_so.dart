// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Somali (`so`).
class AppLocalizationsSo extends AppLocalizations {
  AppLocalizationsSo([String locale = 'so']) : super(locale);

  @override
  String get appName => 'Hage Janaazo';

  @override
  String get appTagline => 'Hagaha diyaarinta janaasada';

  @override
  String get navGuide => 'Hagaha';

  @override
  String get navDuas => 'Ducooyin';

  @override
  String get navSettings => 'Dejinta';

  @override
  String get homeGreeting => 'Assalaamu calaykum';

  @override
  String get homeSections => 'Dooro sida ay u kala horeeyaan';

  @override
  String get categoryGhuslTitle => 'Dhaqida meydka';

  @override
  String get categoryGhuslSubtitle => 'Sida loo dhaqo';

  @override
  String get categoryKafanTitle => 'Kafanidda meydka';

  @override
  String get categoryKafanSubtitle => 'Sida loo kafano';

  @override
  String get categoryJanazahTitle => 'Salaadda janaasada';

  @override
  String get categoryJanazahSubtitle => 'Sida loogu tukado';

  @override
  String get categoryBurialTitle => 'Aasidda meydka';

  @override
  String get categoryBurialSubtitle => 'Sida loo aaso';

  @override
  String stepsCount(int count) {
    return '$count tallaabo';
  }

  @override
  String stepsCountRange(int min, int max) {
    return '$min–$max tallaabo';
  }

  @override
  String get genderSheetTitle => 'Meydku nin miyaa mise dumar?';

  @override
  String get genderMale => 'Nin';

  @override
  String get genderFemale => 'Haweeney';

  @override
  String stepOf(int current, int total) {
    return 'Tallaabo $current / $total';
  }

  @override
  String get start => 'Bilow';

  @override
  String get next => 'Xiga';

  @override
  String get previous => 'Kii hore';

  @override
  String get finish => 'Dhammee';

  @override
  String get close => 'Xir';

  @override
  String get source => 'Tixraac';

  @override
  String get references => 'Tixraacyada';

  @override
  String get referencesEmpty =>
      'Tixraacyadu waxay soo bixi doonaan marka nuxurka la ansixiyo.';

  @override
  String get contentPendingTitle => 'Nuxurka waa la hubinayaa';

  @override
  String get contentPendingBody =>
      'Tilmaamaha qaybtan waxaa lagu dari doonaa marka ay culimadu ansixiyaan.';

  @override
  String get draftBadge => 'Qabyo · lama ansixin';

  @override
  String get illustration => 'Sawir';

  @override
  String get duasTitle => 'Ducooyinka';

  @override
  String get duasIntro => 'Ducooyinka janaasada iyo aaska.';

  @override
  String get duaContextAtDeath => 'Marka qofku dhinto';

  @override
  String get duaContextJanazahPrayer => 'Salaadda janaasada';

  @override
  String get duaContextBurial => 'Aaska';

  @override
  String get duaContextAfterBurial => 'Aaska ka dib';

  @override
  String get duaContextCondolence => 'Tacsida qoyska';

  @override
  String get duaMeaning => 'Macnaha';

  @override
  String get settingsTitle => 'Dejinta';

  @override
  String get settingsLanguage => 'Luqadda';

  @override
  String get settingsAppearance => 'Muuqaalka';

  @override
  String get settingsTheme => 'Midabka shaashadda';

  @override
  String get themeLight => 'Iftiin';

  @override
  String get themeDark => 'Mugdi';

  @override
  String get themeSepia => 'Bunni';

  @override
  String get settingsTextSize => 'Cabbirka qoraalka';

  @override
  String get textSizePreview => 'Qoraalku sidan ayuu u muuqan doonaa.';

  @override
  String get settingsInformation => 'Macluumaad';

  @override
  String get about => 'Ku saabsan';

  @override
  String get aboutBody =>
      'Hage Janaazo waa hage bilaash ah oo qoysaska iyo mutadawiciinta ku caawiya diyaarinta janaasada, tallaabo-tallaabo.';

  @override
  String get disclaimerTitle => 'Ogeysiis';

  @override
  String get disclaimerBody =>
      'App-kani waa hage guud. Haddii xaaladdu gaar tahay, la tasho sheekh ama imaam aad ku kalsoon tahay.';

  @override
  String get privacyNote => 'Internet iyo internet la\'aan wuu ku shaqeeyaa.';

  @override
  String appVersion(String version) {
    return 'Nooca $version';
  }

  @override
  String get categoryPreparationTitle => 'Marka qofku dhinto';

  @override
  String get categoryPreparationSubtitle => 'Waxa la sameeyo';

  @override
  String get statusDraft => 'Qabyo';

  @override
  String get statusPending => 'Sugaya hubin';

  @override
  String get statusVerified => 'La hubiyay · lama ansixin';

  @override
  String get statusApproved => 'La ansixiyay';

  @override
  String get statusRejected => 'La diiday';

  @override
  String get classFardKifayah => 'Farad kifaaya';

  @override
  String get classWajib => 'Waajib';

  @override
  String get classSunnah => 'Sunno';

  @override
  String get classMustahabb => 'Mustaxab';

  @override
  String get classMubah => 'Bannaan';

  @override
  String get classMakruh => 'Makruuh';

  @override
  String get classHaram => 'Xaaraan';

  @override
  String get authQuran => 'Qur\'aan';

  @override
  String get authSahih => 'Saxiix';

  @override
  String get authHasan => 'Xasan';

  @override
  String get authDaif => 'Daciif';

  @override
  String get authAthar => 'Athar';

  @override
  String get originalText => 'Qoraalka asalka ah';

  @override
  String get differencesTitle => 'Kala duwanaanshaha culimada';

  @override
  String get schoolHanafi => 'Xanafi';

  @override
  String get schoolMaliki => 'Maaliki';

  @override
  String get schoolShafii => 'Shaafici';

  @override
  String get schoolHanbali => 'Xanbali';

  @override
  String get schoolMajority => 'Inta badan culimada';

  @override
  String get schoolOther => 'Aragti kale';

  @override
  String get duaContextVisitingGraves => 'Booqashada qabuuraha';

  @override
  String contentVersion(String version) {
    return 'Nooca nuxurka $version';
  }

  @override
  String get updatesTitle => 'Cusboonaysiinta nuxurka';

  @override
  String get updatesAuto => 'Si toos ah u cusboonaysii';

  @override
  String get updatesAutoHint =>
      'Marka internet-ku jiro, maalintii hal mar ayaa la hubiyaa.';

  @override
  String get updatesCheck => 'Hubi hadda';

  @override
  String get updatesClear => 'Nadiifi xaaladda';

  @override
  String get updatesChecking => 'Waa la hubinayaa…';

  @override
  String get updatesLastSuccess => 'Cusboonaysiintii u dambeysay';

  @override
  String get updatesNever => 'Weli ma jirto';

  @override
  String get originBundled => 'ku jira app-ka';

  @override
  String get originDownloaded => 'la soo dejiyay';

  @override
  String get syncUpToDate => 'Nuxurkaagu waa kii ugu dambeeyay.';

  @override
  String get syncUpdated =>
      'Nuxur cusub ayaa la soo dejiyay oo la dhaqangeliyay.';

  @override
  String get syncPending =>
      'Nuxur cusub waa diyaar; wuxuu shaqayn doonaa marka app-ka dib loo furo.';

  @override
  String get syncOffline =>
      'Internet lama helin. Nuxurka hadda jira ayaa la isticmaalayaa.';

  @override
  String get syncServerError =>
      'Adeegga cusboonaysiinta hadda lama heli karo. Mar dambe isku day.';

  @override
  String get syncRejected =>
      'Cusboonaysiintu kama gudbin hubinta, lamana dhaqangelin. Nuxurkaagu isma beddelin.';

  @override
  String get syncNotConfigured =>
      'Cusboonaysiinta internet-ka weli lama diyaarin. Nuxurka oo dhan app-ka ayuu ku jiraa, internet la\'aanna wuu shaqeeyaa.';

  @override
  String get relatedDuas => 'Ducooyinka la xiriira';

  @override
  String get nextStage => 'Qaybta xigta';

  @override
  String get duasGenderMen => 'Rag';

  @override
  String get duasGenderWomen => 'Dumar';

  @override
  String get ifWoman => 'Haddii ay haweeney tahay';

  @override
  String get ifMan => 'Haddii uu nin yahay';

  @override
  String get genderDifferencesTitle => 'Farqiga ragga iyo dumarka';

  @override
  String genderDifferencesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meelood',
      one: '1 meel',
    );
    return '$_temp0';
  }

  @override
  String get genderOnlyWomen => 'Ma jiro (dumarka oo keliya)';

  @override
  String get genderOnlyMen => 'Ma jiro (ragga oo keliya)';

  @override
  String get homeAyahMeaning => 'Naf kastaa waxay dhadhamin doontaa geerida.';

  @override
  String get homeAyahRef => 'Aal-Cimraan: 185';

  @override
  String get evidenceQuran => 'Daliilka aayadda';

  @override
  String get evidenceHadith => 'Daliilka xadiiska';

  @override
  String get evidenceAthar => 'Daliilka (qowl salaf)';

  @override
  String refHadith(String number) {
    return 'Xadiis $number';
  }

  @override
  String refVerse(String number) {
    return 'Aayadda $number';
  }

  @override
  String get contactTitle => 'Xiriirka';

  @override
  String get contactWhatsApp => 'WhatsApp';

  @override
  String get contactOpenFailed =>
      'Lama furi karo. Fadlan gacanta ku wac lambarka.';

  @override
  String get contactEmail => 'Email';

  @override
  String get updateRequiredTitle => 'Cusboonaysii app-ka';

  @override
  String get updateRequiredBody =>
      'Nooc cusub oo Hage Janaazo ah ayaa diyaar ah. Fadlan cusboonaysii si aad u sii isticmaasho.';

  @override
  String get updateNow => 'Cusboonaysii';

  @override
  String get updateOpenFailed =>
      'Dukaanka lama furi karo. Ka raadi Hage Janaazo Play Store ama App Store.';

  @override
  String get updateAvailableTitle => 'Nooc cusub ayaa diyaar ah';

  @override
  String get updateAvailableBody =>
      'Cusboonaysii Hage Janaazo si aad u hesho nooca ugu dambeeyay.';

  @override
  String get updateLater => 'Hadda maya';
}
