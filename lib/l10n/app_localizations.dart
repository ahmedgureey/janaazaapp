import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_so.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('so'),
  ];

  /// No description provided for @appName.
  ///
  /// In so, this message translates to:
  /// **'Hage Janaazo'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In so, this message translates to:
  /// **'Hagaha diyaarinta janaasada'**
  String get appTagline;

  /// No description provided for @navGuide.
  ///
  /// In so, this message translates to:
  /// **'Hagaha'**
  String get navGuide;

  /// No description provided for @navDuas.
  ///
  /// In so, this message translates to:
  /// **'Ducooyin'**
  String get navDuas;

  /// No description provided for @navSettings.
  ///
  /// In so, this message translates to:
  /// **'Dejinta'**
  String get navSettings;

  /// No description provided for @homeGreeting.
  ///
  /// In so, this message translates to:
  /// **'Assalaamu calaykum'**
  String get homeGreeting;

  /// No description provided for @homeSections.
  ///
  /// In so, this message translates to:
  /// **'Dooro sida ay u kala horeeyaan'**
  String get homeSections;

  /// No description provided for @categoryGhuslTitle.
  ///
  /// In so, this message translates to:
  /// **'Dhaqida meydka'**
  String get categoryGhuslTitle;

  /// No description provided for @categoryGhuslSubtitle.
  ///
  /// In so, this message translates to:
  /// **'Sida loo dhaqo'**
  String get categoryGhuslSubtitle;

  /// No description provided for @categoryKafanTitle.
  ///
  /// In so, this message translates to:
  /// **'Kafanidda meydka'**
  String get categoryKafanTitle;

  /// No description provided for @categoryKafanSubtitle.
  ///
  /// In so, this message translates to:
  /// **'Sida loo kafano'**
  String get categoryKafanSubtitle;

  /// No description provided for @categoryJanazahTitle.
  ///
  /// In so, this message translates to:
  /// **'Salaadda janaasada'**
  String get categoryJanazahTitle;

  /// No description provided for @categoryJanazahSubtitle.
  ///
  /// In so, this message translates to:
  /// **'Sida loogu tukado'**
  String get categoryJanazahSubtitle;

  /// No description provided for @categoryBurialTitle.
  ///
  /// In so, this message translates to:
  /// **'Aasidda meydka'**
  String get categoryBurialTitle;

  /// No description provided for @categoryBurialSubtitle.
  ///
  /// In so, this message translates to:
  /// **'Sida loo aaso'**
  String get categoryBurialSubtitle;

  /// No description provided for @stepsCount.
  ///
  /// In so, this message translates to:
  /// **'{count} tallaabo'**
  String stepsCount(int count);

  /// No description provided for @stepsCountRange.
  ///
  /// In so, this message translates to:
  /// **'{min}–{max} tallaabo'**
  String stepsCountRange(int min, int max);

  /// No description provided for @genderSheetTitle.
  ///
  /// In so, this message translates to:
  /// **'Meydku nin miyaa mise dumar?'**
  String get genderSheetTitle;

  /// No description provided for @genderMale.
  ///
  /// In so, this message translates to:
  /// **'Nin'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In so, this message translates to:
  /// **'Haweeney'**
  String get genderFemale;

  /// No description provided for @stepOf.
  ///
  /// In so, this message translates to:
  /// **'Tallaabo {current} / {total}'**
  String stepOf(int current, int total);

  /// No description provided for @start.
  ///
  /// In so, this message translates to:
  /// **'Bilow'**
  String get start;

  /// No description provided for @next.
  ///
  /// In so, this message translates to:
  /// **'Xiga'**
  String get next;

  /// No description provided for @previous.
  ///
  /// In so, this message translates to:
  /// **'Kii hore'**
  String get previous;

  /// No description provided for @finish.
  ///
  /// In so, this message translates to:
  /// **'Dhammee'**
  String get finish;

  /// No description provided for @close.
  ///
  /// In so, this message translates to:
  /// **'Xir'**
  String get close;

  /// No description provided for @source.
  ///
  /// In so, this message translates to:
  /// **'Tixraac'**
  String get source;

  /// No description provided for @references.
  ///
  /// In so, this message translates to:
  /// **'Tixraacyada'**
  String get references;

  /// No description provided for @referencesEmpty.
  ///
  /// In so, this message translates to:
  /// **'Tixraacyadu waxay soo bixi doonaan marka nuxurka la ansixiyo.'**
  String get referencesEmpty;

  /// No description provided for @contentPendingTitle.
  ///
  /// In so, this message translates to:
  /// **'Nuxurka waa la hubinayaa'**
  String get contentPendingTitle;

  /// No description provided for @contentPendingBody.
  ///
  /// In so, this message translates to:
  /// **'Tilmaamaha qaybtan waxaa lagu dari doonaa marka ay culimadu ansixiyaan.'**
  String get contentPendingBody;

  /// No description provided for @draftBadge.
  ///
  /// In so, this message translates to:
  /// **'Qabyo · lama ansixin'**
  String get draftBadge;

  /// No description provided for @illustration.
  ///
  /// In so, this message translates to:
  /// **'Sawir'**
  String get illustration;

  /// No description provided for @duasTitle.
  ///
  /// In so, this message translates to:
  /// **'Ducooyinka'**
  String get duasTitle;

  /// No description provided for @duasIntro.
  ///
  /// In so, this message translates to:
  /// **'Ducooyinka janaasada iyo aaska.'**
  String get duasIntro;

  /// No description provided for @duaContextAtDeath.
  ///
  /// In so, this message translates to:
  /// **'Marka qofku dhinto'**
  String get duaContextAtDeath;

  /// No description provided for @duaContextJanazahPrayer.
  ///
  /// In so, this message translates to:
  /// **'Salaadda janaasada'**
  String get duaContextJanazahPrayer;

  /// No description provided for @duaContextBurial.
  ///
  /// In so, this message translates to:
  /// **'Aaska'**
  String get duaContextBurial;

  /// No description provided for @duaContextAfterBurial.
  ///
  /// In so, this message translates to:
  /// **'Aaska ka dib'**
  String get duaContextAfterBurial;

  /// No description provided for @duaContextCondolence.
  ///
  /// In so, this message translates to:
  /// **'Tacsida qoyska'**
  String get duaContextCondolence;

  /// No description provided for @duaMeaning.
  ///
  /// In so, this message translates to:
  /// **'Macnaha'**
  String get duaMeaning;

  /// No description provided for @settingsTitle.
  ///
  /// In so, this message translates to:
  /// **'Dejinta'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In so, this message translates to:
  /// **'Luqadda'**
  String get settingsLanguage;

  /// No description provided for @settingsAppearance.
  ///
  /// In so, this message translates to:
  /// **'Muuqaalka'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In so, this message translates to:
  /// **'Midabka shaashadda'**
  String get settingsTheme;

  /// No description provided for @themeLight.
  ///
  /// In so, this message translates to:
  /// **'Iftiin'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In so, this message translates to:
  /// **'Mugdi'**
  String get themeDark;

  /// No description provided for @themeSepia.
  ///
  /// In so, this message translates to:
  /// **'Bunni'**
  String get themeSepia;

  /// No description provided for @settingsTextSize.
  ///
  /// In so, this message translates to:
  /// **'Cabbirka qoraalka'**
  String get settingsTextSize;

  /// No description provided for @textSizePreview.
  ///
  /// In so, this message translates to:
  /// **'Qoraalku sidan ayuu u muuqan doonaa.'**
  String get textSizePreview;

  /// No description provided for @settingsInformation.
  ///
  /// In so, this message translates to:
  /// **'Macluumaad'**
  String get settingsInformation;

  /// No description provided for @about.
  ///
  /// In so, this message translates to:
  /// **'Ku saabsan'**
  String get about;

  /// No description provided for @aboutBody.
  ///
  /// In so, this message translates to:
  /// **'Hage Janaazo waa hage bilaash ah oo qoysaska iyo mutadawiciinta ku caawiya diyaarinta janaasada, tallaabo-tallaabo.'**
  String get aboutBody;

  /// No description provided for @disclaimerTitle.
  ///
  /// In so, this message translates to:
  /// **'Ogeysiis'**
  String get disclaimerTitle;

  /// No description provided for @disclaimerBody.
  ///
  /// In so, this message translates to:
  /// **'App-kani waa hage guud. Haddii xaaladdu gaar tahay, la tasho sheekh ama imaam aad ku kalsoon tahay.'**
  String get disclaimerBody;

  /// No description provided for @privacyNote.
  ///
  /// In so, this message translates to:
  /// **'Internet iyo internet la\'aan wuu ku shaqeeyaa.'**
  String get privacyNote;

  /// No description provided for @appVersion.
  ///
  /// In so, this message translates to:
  /// **'Nooca {version}'**
  String appVersion(String version);

  /// No description provided for @categoryPreparationTitle.
  ///
  /// In so, this message translates to:
  /// **'Marka qofku dhinto'**
  String get categoryPreparationTitle;

  /// No description provided for @categoryPreparationSubtitle.
  ///
  /// In so, this message translates to:
  /// **'Waxa la sameeyo'**
  String get categoryPreparationSubtitle;

  /// No description provided for @statusDraft.
  ///
  /// In so, this message translates to:
  /// **'Qabyo'**
  String get statusDraft;

  /// No description provided for @statusPending.
  ///
  /// In so, this message translates to:
  /// **'Sugaya hubin'**
  String get statusPending;

  /// No description provided for @statusVerified.
  ///
  /// In so, this message translates to:
  /// **'La hubiyay · lama ansixin'**
  String get statusVerified;

  /// No description provided for @statusApproved.
  ///
  /// In so, this message translates to:
  /// **'La ansixiyay'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In so, this message translates to:
  /// **'La diiday'**
  String get statusRejected;

  /// No description provided for @classFardKifayah.
  ///
  /// In so, this message translates to:
  /// **'Farad kifaaya'**
  String get classFardKifayah;

  /// No description provided for @classWajib.
  ///
  /// In so, this message translates to:
  /// **'Waajib'**
  String get classWajib;

  /// No description provided for @classSunnah.
  ///
  /// In so, this message translates to:
  /// **'Sunno'**
  String get classSunnah;

  /// No description provided for @classMustahabb.
  ///
  /// In so, this message translates to:
  /// **'Mustaxab'**
  String get classMustahabb;

  /// No description provided for @classMubah.
  ///
  /// In so, this message translates to:
  /// **'Bannaan'**
  String get classMubah;

  /// No description provided for @classMakruh.
  ///
  /// In so, this message translates to:
  /// **'Makruuh'**
  String get classMakruh;

  /// No description provided for @classHaram.
  ///
  /// In so, this message translates to:
  /// **'Xaaraan'**
  String get classHaram;

  /// No description provided for @authQuran.
  ///
  /// In so, this message translates to:
  /// **'Qur\'aan'**
  String get authQuran;

  /// No description provided for @authSahih.
  ///
  /// In so, this message translates to:
  /// **'Saxiix'**
  String get authSahih;

  /// No description provided for @authHasan.
  ///
  /// In so, this message translates to:
  /// **'Xasan'**
  String get authHasan;

  /// No description provided for @authDaif.
  ///
  /// In so, this message translates to:
  /// **'Daciif'**
  String get authDaif;

  /// No description provided for @authAthar.
  ///
  /// In so, this message translates to:
  /// **'Athar'**
  String get authAthar;

  /// No description provided for @originalText.
  ///
  /// In so, this message translates to:
  /// **'Qoraalka asalka ah'**
  String get originalText;

  /// No description provided for @differencesTitle.
  ///
  /// In so, this message translates to:
  /// **'Kala duwanaanshaha culimada'**
  String get differencesTitle;

  /// No description provided for @schoolHanafi.
  ///
  /// In so, this message translates to:
  /// **'Xanafi'**
  String get schoolHanafi;

  /// No description provided for @schoolMaliki.
  ///
  /// In so, this message translates to:
  /// **'Maaliki'**
  String get schoolMaliki;

  /// No description provided for @schoolShafii.
  ///
  /// In so, this message translates to:
  /// **'Shaafici'**
  String get schoolShafii;

  /// No description provided for @schoolHanbali.
  ///
  /// In so, this message translates to:
  /// **'Xanbali'**
  String get schoolHanbali;

  /// No description provided for @schoolMajority.
  ///
  /// In so, this message translates to:
  /// **'Inta badan culimada'**
  String get schoolMajority;

  /// No description provided for @schoolOther.
  ///
  /// In so, this message translates to:
  /// **'Aragti kale'**
  String get schoolOther;

  /// No description provided for @duaContextVisitingGraves.
  ///
  /// In so, this message translates to:
  /// **'Booqashada qabuuraha'**
  String get duaContextVisitingGraves;

  /// No description provided for @contentVersion.
  ///
  /// In so, this message translates to:
  /// **'Nooca nuxurka {version}'**
  String contentVersion(String version);

  /// No description provided for @updatesTitle.
  ///
  /// In so, this message translates to:
  /// **'Cusboonaysiinta nuxurka'**
  String get updatesTitle;

  /// No description provided for @updatesAuto.
  ///
  /// In so, this message translates to:
  /// **'Si toos ah u cusboonaysii'**
  String get updatesAuto;

  /// No description provided for @updatesAutoHint.
  ///
  /// In so, this message translates to:
  /// **'Marka internet-ku jiro, maalintii hal mar ayaa la hubiyaa.'**
  String get updatesAutoHint;

  /// No description provided for @updatesCheck.
  ///
  /// In so, this message translates to:
  /// **'Hubi hadda'**
  String get updatesCheck;

  /// No description provided for @updatesClear.
  ///
  /// In so, this message translates to:
  /// **'Nadiifi xaaladda'**
  String get updatesClear;

  /// No description provided for @updatesChecking.
  ///
  /// In so, this message translates to:
  /// **'Waa la hubinayaa…'**
  String get updatesChecking;

  /// No description provided for @updatesLastSuccess.
  ///
  /// In so, this message translates to:
  /// **'Cusboonaysiintii u dambeysay'**
  String get updatesLastSuccess;

  /// No description provided for @updatesNever.
  ///
  /// In so, this message translates to:
  /// **'Weli ma jirto'**
  String get updatesNever;

  /// No description provided for @originBundled.
  ///
  /// In so, this message translates to:
  /// **'ku jira app-ka'**
  String get originBundled;

  /// No description provided for @originDownloaded.
  ///
  /// In so, this message translates to:
  /// **'la soo dejiyay'**
  String get originDownloaded;

  /// No description provided for @syncUpToDate.
  ///
  /// In so, this message translates to:
  /// **'Nuxurkaagu waa kii ugu dambeeyay.'**
  String get syncUpToDate;

  /// No description provided for @syncUpdated.
  ///
  /// In so, this message translates to:
  /// **'Nuxur cusub ayaa la soo dejiyay oo la dhaqangeliyay.'**
  String get syncUpdated;

  /// No description provided for @syncPending.
  ///
  /// In so, this message translates to:
  /// **'Nuxur cusub waa diyaar; wuxuu shaqayn doonaa marka app-ka dib loo furo.'**
  String get syncPending;

  /// No description provided for @syncOffline.
  ///
  /// In so, this message translates to:
  /// **'Internet lama helin. Nuxurka hadda jira ayaa la isticmaalayaa.'**
  String get syncOffline;

  /// No description provided for @syncServerError.
  ///
  /// In so, this message translates to:
  /// **'Adeegga cusboonaysiinta hadda lama heli karo. Mar dambe isku day.'**
  String get syncServerError;

  /// No description provided for @syncRejected.
  ///
  /// In so, this message translates to:
  /// **'Cusboonaysiintu kama gudbin hubinta, lamana dhaqangelin. Nuxurkaagu isma beddelin.'**
  String get syncRejected;

  /// No description provided for @syncNotConfigured.
  ///
  /// In so, this message translates to:
  /// **'Cusboonaysiinta internet-ka weli lama diyaarin. Nuxurka oo dhan app-ka ayuu ku jiraa, internet la\'aanna wuu shaqeeyaa.'**
  String get syncNotConfigured;

  /// Heading/link on a step or category to duas that come from the same hadith
  ///
  /// In so, this message translates to:
  /// **'Ducooyinka la xiriira'**
  String get relatedDuas;

  /// Link at the end of a category to the next stage of the funeral
  ///
  /// In so, this message translates to:
  /// **'Qaybta xigta'**
  String get nextStage;

  /// Duas tab: show the wording for a male deceased
  ///
  /// In so, this message translates to:
  /// **'Rag'**
  String get duasGenderMen;

  /// Duas tab: show the wording for a female deceased
  ///
  /// In so, this message translates to:
  /// **'Dumar'**
  String get duasGenderWomen;

  /// Heading of the box on a step that shows the woman's version
  ///
  /// In so, this message translates to:
  /// **'Haddii ay haweeney tahay'**
  String get ifWoman;

  /// Heading of the box on a step that shows the man's version
  ///
  /// In so, this message translates to:
  /// **'Haddii uu nin yahay'**
  String get ifMan;

  /// Card on a stage list listing where men and women differ
  ///
  /// In so, this message translates to:
  /// **'Farqiga ragga iyo dumarka'**
  String get genderDifferencesTitle;

  /// Number of differences
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =1{1 meel} other{{count} meelood}}'**
  String genderDifferencesCount(int count);

  /// Man column when a step exists only for women
  ///
  /// In so, this message translates to:
  /// **'Ma jiro (dumarka oo keliya)'**
  String get genderOnlyWomen;

  /// Woman column when a step exists only for men
  ///
  /// In so, this message translates to:
  /// **'Ma jiro (ragga oo keliya)'**
  String get genderOnlyMen;

  /// Meaning of Qur'an 3:185 shown on Home
  ///
  /// In so, this message translates to:
  /// **'Naf kastaa waxay dhadhamin doontaa geerida.'**
  String get homeAyahMeaning;

  /// Reference of the Home ayah
  ///
  /// In so, this message translates to:
  /// **'Aal-Cimraan: 185'**
  String get homeAyahRef;

  /// Heading of a step's Arabic text when it is a Qur'an verse
  ///
  /// In so, this message translates to:
  /// **'Daliilka aayadda'**
  String get evidenceQuran;

  /// Heading of a step's Arabic text when it is a hadith
  ///
  /// In so, this message translates to:
  /// **'Daliilka xadiiska'**
  String get evidenceHadith;

  /// Heading when the Arabic text is a saying of an early scholar
  ///
  /// In so, this message translates to:
  /// **'Daliilka (qowl salaf)'**
  String get evidenceAthar;

  /// Hadith number in a reference
  ///
  /// In so, this message translates to:
  /// **'Xadiis {number}'**
  String refHadith(String number);

  /// Verse number in a reference
  ///
  /// In so, this message translates to:
  /// **'Aayadda {number}'**
  String refVerse(String number);

  /// Settings section with the contact card
  ///
  /// In so, this message translates to:
  /// **'Xiriirka'**
  String get contactTitle;

  /// No description provided for @contactWhatsApp.
  ///
  /// In so, this message translates to:
  /// **'WhatsApp'**
  String get contactWhatsApp;

  /// No description provided for @contactOpenFailed.
  ///
  /// In so, this message translates to:
  /// **'Lama furi karo. Fadlan gacanta ku wac lambarka.'**
  String get contactOpenFailed;

  /// No description provided for @contactEmail.
  ///
  /// In so, this message translates to:
  /// **'Email'**
  String get contactEmail;

  /// Title of the screen shown when this app version is too old
  ///
  /// In so, this message translates to:
  /// **'Cusboonaysii app-ka'**
  String get updateRequiredTitle;

  /// Explains that the user must update the app
  ///
  /// In so, this message translates to:
  /// **'Nooc cusub oo Hage Janaazo ah ayaa diyaar ah. Fadlan cusboonaysii si aad u sii isticmaasho.'**
  String get updateRequiredBody;

  /// Button that opens the app store
  ///
  /// In so, this message translates to:
  /// **'Cusboonaysii'**
  String get updateNow;

  /// Shown when the store link could not be opened
  ///
  /// In so, this message translates to:
  /// **'Dukaanka lama furi karo. Ka raadi Hage Janaazo Play Store ama App Store.'**
  String get updateOpenFailed;

  /// Title of the closable card when a newer app version exists
  ///
  /// In so, this message translates to:
  /// **'Nooc cusub ayaa diyaar ah'**
  String get updateAvailableTitle;

  /// Body of the closable update card
  ///
  /// In so, this message translates to:
  /// **'Cusboonaysii Hage Janaazo si aad u hesho nooca ugu dambeeyay.'**
  String get updateAvailableBody;

  /// Closes the optional update card
  ///
  /// In so, this message translates to:
  /// **'Hadda maya'**
  String get updateLater;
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
      <String>['ar', 'en', 'so'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'so':
      return AppLocalizationsSo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
