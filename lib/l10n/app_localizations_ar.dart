// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Hagaha Janazo';

  @override
  String get appTagline => 'دليل تجهيز الجنازة خطوة بخطوة';

  @override
  String get navGuide => 'الدليل';

  @override
  String get navDuas => 'الأدعية';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get homeGreeting => 'السلام عليكم';

  @override
  String get homeSections => 'اختر القسم الذي تحتاجه';

  @override
  String get categoryGhuslTitle => 'غسل الميت';

  @override
  String get categoryGhuslSubtitle => 'كيفية تغسيل الميت';

  @override
  String get categoryKafanTitle => 'تكفين الميت';

  @override
  String get categoryKafanSubtitle => 'كيفية تكفين الميت';

  @override
  String get categoryJanazahTitle => 'صلاة الجنازة';

  @override
  String get categoryJanazahSubtitle => 'كيفية الصلاة على الميت';

  @override
  String get categoryBurialTitle => 'دفن الميت';

  @override
  String get categoryBurialSubtitle => 'كيفية دفن الميت';

  @override
  String stepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خطوة',
      few: '$count خطوات',
      two: 'خطوتان',
      one: 'خطوة واحدة',
      zero: 'لا خطوات',
    );
    return '$_temp0';
  }

  @override
  String stepsCountRange(int min, int max) {
    return '$min–$max خطوات';
  }

  @override
  String get genderSheetTitle => 'هل المتوفى رجل أم امرأة؟';

  @override
  String get genderMale => 'رجل';

  @override
  String get genderFemale => 'امرأة';

  @override
  String stepOf(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get start => 'ابدأ';

  @override
  String get next => 'التالي';

  @override
  String get previous => 'السابق';

  @override
  String get finish => 'إنهاء';

  @override
  String get close => 'إغلاق';

  @override
  String get source => 'المرجع';

  @override
  String get references => 'المراجع والمصادر';

  @override
  String get referencesEmpty => 'ستُضاف المراجع بعد اعتماد المحتوى.';

  @override
  String get contentPendingTitle => 'المحتوى قيد المراجعة';

  @override
  String get contentPendingBody =>
      'ستُضاف إرشادات هذا القسم بعد اعتمادها من أهل العلم.';

  @override
  String get draftBadge => 'مسودة · غير معتمد';

  @override
  String get illustration => 'رسم توضيحي';

  @override
  String get duasTitle => 'الأدعية';

  @override
  String get duasIntro => 'أدعية الجنازة والدفن.';

  @override
  String get duaContextAtDeath => 'عند الوفاة';

  @override
  String get duaContextJanazahPrayer => 'صلاة الجنازة';

  @override
  String get duaContextBurial => 'عند الدفن';

  @override
  String get duaContextAfterBurial => 'بعد الدفن';

  @override
  String get duaContextCondolence => 'تعزية أهل الميت';

  @override
  String get duaMeaning => 'المعنى';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsTheme => 'السمة';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsTextSize => 'حجم الخط';

  @override
  String get textSizePreview => 'سيظهر النص بهذا الحجم.';

  @override
  String get settingsInformation => 'معلومات';

  @override
  String get about => 'حول التطبيق';

  @override
  String get aboutBody =>
      'تطبيق Hagaha Janazo دليل مجاني يساعد الأسر والمتطوعين على تجهيز الجنازة خطوة بخطوة.';

  @override
  String get disclaimerTitle => 'تنبيه';

  @override
  String get disclaimerBody =>
      'هذا التطبيق دليل عام. في الحالات الخاصة، استشر عالمًا أو إمامًا تثق به.';

  @override
  String get privacyNote => 'يعمل مع الإنترنت وبدونه.';

  @override
  String appVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get categoryPreparationTitle => 'عند الاحتضار والوفاة';

  @override
  String get categoryPreparationSubtitle => 'ما يُفعل أولًا';

  @override
  String get statusDraft => 'مسودة';

  @override
  String get statusPending => 'بانتظار التحقق';

  @override
  String get statusVerified => 'تم التحقق · غير معتمد';

  @override
  String get statusApproved => 'معتمد';

  @override
  String get statusRejected => 'مرفوض';

  @override
  String get classFardKifayah => 'فرض كفاية';

  @override
  String get classWajib => 'واجب';

  @override
  String get classSunnah => 'سنة';

  @override
  String get classMustahabb => 'مستحب';

  @override
  String get classMubah => 'مباح';

  @override
  String get classMakruh => 'مكروه';

  @override
  String get classHaram => 'حرام';

  @override
  String get authQuran => 'قرآن';

  @override
  String get authSahih => 'صحيح';

  @override
  String get authHasan => 'حسن';

  @override
  String get authDaif => 'ضعيف';

  @override
  String get authAthar => 'أثر';

  @override
  String get originalText => 'النص الأصلي';

  @override
  String get differencesTitle => 'خلاف الفقهاء';

  @override
  String get schoolHanafi => 'الحنفية';

  @override
  String get schoolMaliki => 'المالكية';

  @override
  String get schoolShafii => 'الشافعية';

  @override
  String get schoolHanbali => 'الحنابلة';

  @override
  String get schoolMajority => 'الجمهور';

  @override
  String get schoolOther => 'قول آخر';

  @override
  String get duaContextVisitingGraves => 'زيارة القبور';

  @override
  String contentVersion(String version) {
    return 'إصدار المحتوى $version';
  }

  @override
  String get updatesTitle => 'تحديثات المحتوى';

  @override
  String get updatesAuto => 'التحديث التلقائي';

  @override
  String get updatesAutoHint => 'يتحقق مرة يوميًا عند توفر الاتصال.';

  @override
  String get updatesCheck => 'تحقق الآن';

  @override
  String get updatesClear => 'مسح الحالة';

  @override
  String get updatesChecking => 'جارٍ التحقق…';

  @override
  String get updatesLastSuccess => 'آخر تحديث ناجح';

  @override
  String get updatesNever => 'لا يوجد';

  @override
  String get originBundled => 'مضمّن';

  @override
  String get originDownloaded => 'تم تنزيله';

  @override
  String get syncUpToDate => 'المحتوى محدّث.';

  @override
  String get syncUpdated => 'تم تنزيل محتوى جديد وتطبيقه.';

  @override
  String get syncPending =>
      'المحتوى الجديد جاهز وسيُستخدم عند فتح التطبيق مرة أخرى.';

  @override
  String get syncOffline => 'لا يوجد اتصال. ما زال المحتوى الحالي مستخدمًا.';

  @override
  String get syncServerError => 'خدمة التحديث غير متاحة حاليًا. حاول لاحقًا.';

  @override
  String get syncRejected =>
      'فشل التحقق من التحديث فلم يُطبَّق. لم يتغير المحتوى الحالي.';

  @override
  String get syncNotConfigured =>
      'التحديثات عبر الإنترنت غير مفعّلة. كل المحتوى مضمّن في التطبيق ويعمل دون اتصال.';

  @override
  String get relatedDuas => 'أدعية ذات صلة';

  @override
  String get nextStage => 'المرحلة التالية';

  @override
  String get duasGenderMen => 'رجل';

  @override
  String get duasGenderWomen => 'امرأة';

  @override
  String get ifWoman => 'إن كانت امرأة';

  @override
  String get ifMan => 'إن كان رجلاً';

  @override
  String get genderDifferencesTitle => 'الفرق بين الرجل والمرأة';

  @override
  String genderDifferencesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موضعًا',
      few: '$count مواضع',
      two: 'موضعان',
      one: 'موضع واحد',
    );
    return '$_temp0';
  }

  @override
  String get genderOnlyWomen => 'لا يوجد (للنساء فقط)';

  @override
  String get genderOnlyMen => 'لا يوجد (للرجال فقط)';

  @override
  String get homeAyahMeaning => 'كل نفس ذائقة الموت.';

  @override
  String get homeAyahRef => 'آل عمران: ١٨٥';

  @override
  String get evidenceQuran => 'الدليل من القرآن';

  @override
  String get evidenceHadith => 'الدليل من الحديث';

  @override
  String get evidenceAthar => 'الدليل (أثر)';

  @override
  String refHadith(String number) {
    return 'حديث $number';
  }

  @override
  String refVerse(String number) {
    return 'الآية $number';
  }

  @override
  String get contactTitle => 'التواصل';

  @override
  String get contactWhatsApp => 'واتساب';

  @override
  String get contactOpenFailed => 'تعذّر الفتح. يُرجى الاتصال بالرقم يدويًا.';

  @override
  String get contactEmail => 'البريد الإلكتروني';
}
