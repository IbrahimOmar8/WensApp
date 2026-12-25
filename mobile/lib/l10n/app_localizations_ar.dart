// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'ونس';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get register => 'إنشاء حساب';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get fullName => 'الاسم بالكامل';

  @override
  String get phoneOptional => 'رقم الهاتف (اختياري)';

  @override
  String get noAccount => 'ليس لدي حساب';

  @override
  String get haveAccount => 'لدي حساب بالفعل';

  @override
  String get caregiverRegisterTitle => 'إنشاء حساب لمقدم الرعاية';

  @override
  String get errorRequired => 'هذا الحقل مطلوب';

  @override
  String get errorEmailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get errorPasswordShort => 'استخدم 8 أحرف على الأقل';

  @override
  String get errorNetwork => 'تعذر الاتصال بالخادم. تحقق من الإنترنت.';

  @override
  String get errorWrongCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get errorForbidden => 'ليس لديك صلاحية الوصول إلى هذا المريض';

  @override
  String get errorValidation => 'راجع البيانات التي أدخلتها';

  @override
  String get errorEmailTaken => 'هذا البريد الإلكتروني مسجل بالفعل';

  @override
  String get errorServer => 'حدث خطأ في الخادم. حاول مرة أخرى لاحقًا.';

  @override
  String welcomeUser(String name) {
    return 'أهلًا، $name';
  }

  @override
  String get patientHomeTitle => 'أدويتي';

  @override
  String get patientHomeEmpty => 'ستظهر تذكيراتك هنا.';

  @override
  String get caregiverHomeTitle => 'لوحة الرعاية';

  @override
  String get caregiverHomeEmpty => 'أضف المريض لتبدأ.';

  @override
  String get patientRegisterTitle => 'إنشاء حساب مريض';

  @override
  String get imAPatient => 'أنا مريض';

  @override
  String get errorConflict => 'هذا موجود بالفعل أو تم الوصول للحد الأقصى';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get addPatient => 'إضافة مريض';

  @override
  String get patientName => 'اسم المريض';

  @override
  String get cancel => 'إلغاء';

  @override
  String get add => 'إضافة';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get copy => 'نسخ';

  @override
  String get call => 'اتصال';

  @override
  String get deviceLinked => 'تم ربط الجهاز';

  @override
  String get deviceNotLinked => 'الجهاز غير مرتبط';

  @override
  String get inviteCodeTitle => 'رمز الدعوة';

  @override
  String get generateCode => 'إنشاء رمز';

  @override
  String get generateNewCode => 'إنشاء رمز جديد';

  @override
  String get inviteCodeHint => 'صالح لمدة 24 ساعة ويعمل مرة واحدة.';

  @override
  String get medicalProfile => 'الملف الطبي';

  @override
  String get dateOfBirth => 'تاريخ الميلاد';

  @override
  String get gender => 'النوع';

  @override
  String get bloodType => 'فصيلة الدم';

  @override
  String get diagnosis => 'التشخيص';

  @override
  String get allergies => 'الحساسية';

  @override
  String get doctorName => 'اسم الطبيب';

  @override
  String get doctorPhone => 'هاتف الطبيب';

  @override
  String get notes => 'ملاحظات';

  @override
  String get profileSaved => 'تم حفظ الملف';

  @override
  String get emergencyContacts => 'جهات اتصال الطوارئ';

  @override
  String get addContact => 'إضافة جهة اتصال';

  @override
  String get contactName => 'الاسم';

  @override
  String get contactPhone => 'الهاتف';

  @override
  String get relationship => 'صلة القرابة (اختياري)';

  @override
  String get contactsLimit => 'يمكنك إضافة 5 جهات اتصال كحد أقصى.';

  @override
  String get linkTitle => 'ربط هذا الجهاز';

  @override
  String get linkInstructions =>
      'اطلب من مقدم الرعاية الرمز المكون من 6 أرقام وأدخله هنا.';

  @override
  String get codeLabel => 'رمز الدعوة';

  @override
  String get linkButton => 'ربط';

  @override
  String get errorBadCode => 'الرمز خاطئ أو منتهي الصلاحية';

  @override
  String get errorCodeFormat => 'أدخل الأرقام الستة';

  @override
  String get errorAlreadyLinked => 'هذا الحساب مرتبط بمريض بالفعل';

  @override
  String get medicines => 'الأدوية';

  @override
  String get addMedicine => 'إضافة دواء';

  @override
  String get editMedicine => 'تعديل الدواء';

  @override
  String get medicineName => 'اسم الدواء';

  @override
  String get dosage => 'الجرعة (مثل 5 ملجم)';

  @override
  String get instructionsOptional => 'تعليمات (اختياري)';

  @override
  String get addTime => 'إضافة موعد';

  @override
  String get everyDay => 'كل يوم';

  @override
  String get selectedDays => 'أيام محددة';

  @override
  String get timeRequired => 'أضف موعدًا واحدًا على الأقل';

  @override
  String get noMedicinesYet => 'لا توجد أدوية بعد. اضغط إضافة دواء للبدء.';

  @override
  String get deleteMedicineHint =>
      'ستُحذف الجرعات القادمة وتبقى الجرعات السابقة في السجل.';

  @override
  String get todayTitle => 'اليوم';

  @override
  String get noDosesToday => 'لا أدوية اليوم.';

  @override
  String get nextDose => 'التالية';

  @override
  String get doseStatusPending => 'في الانتظار';

  @override
  String get doseStatusTaken => 'تم أخذها';

  @override
  String get doseStatusSkipped => 'تم تخطيها';

  @override
  String get doseStatusMissed => 'فائتة';

  @override
  String deleteMedicineQuestion(String name) {
    return 'حذف $name؟';
  }

  @override
  String get reminderTitle => 'حان موعد دوائك';

  @override
  String get doseTaken => 'أخذته';

  @override
  String get doseSnooze => 'ذكّرني بعد 10 دقائق';

  @override
  String get doseSkip => 'تخطي هذه الجرعة';

  @override
  String get snoozeLimit => 'لا يمكن تأجيل هذه الجرعة مرة أخرى.';

  @override
  String get actionSaved => 'تم. سيتم الإرسال عند عودة الإنترنت.';

  @override
  String get actionSent => 'تم.';

  @override
  String get alreadyAnswered => 'تم الرد على هذه الجرعة من قبل.';

  @override
  String get markTaken => 'تسجيل كمأخوذة';

  @override
  String get alerts => 'التنبيهات';

  @override
  String get noAlerts => 'لا توجد تنبيهات.';

  @override
  String get acknowledge => 'تأكيد الاستلام';

  @override
  String get acknowledged => 'تم الاستلام';

  @override
  String get appointments => 'المواعيد';

  @override
  String get noAppointments => 'لا توجد مواعيد قادمة.';

  @override
  String get addAppointment => 'إضافة موعد';

  @override
  String get appointmentTitle => 'العنوان';

  @override
  String get appointmentPlace => 'المكان';

  @override
  String get appointmentDateTime => 'التاريخ والوقت';

  @override
  String get appointmentInPast => 'اختر وقتاً في المستقبل.';

  @override
  String get dosesToday => 'جرعات اليوم';

  @override
  String get location => 'الموقع';

  @override
  String get noLocationYet => 'لم يرسل جهاز المريض موقعاً بعد.';

  @override
  String get lastSeen => 'آخر ظهور';

  @override
  String get battery => 'البطارية';

  @override
  String get openInMaps => 'فتح في الخرائط';

  @override
  String get locationConsentTitle => 'مشاركة موقعك؟';

  @override
  String get locationConsentBody =>
      'يستطيع أهلك رؤية مكانك لمساعدتك إذا ضللت الطريق. يمكنك الرفض.';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get agree => 'موافق';

  @override
  String get sosHold => 'اضغط 3 ثوانٍ لطلب المساعدة';

  @override
  String get sosKeepHolding => 'استمر في الضغط...';

  @override
  String get sosSent => 'المساعدة في الطريق. تم تنبيه أهلك.';

  @override
  String get report => 'التقرير';

  @override
  String get sharePdf => 'مشاركة PDF';

  @override
  String get last7Days => '7 أيام';

  @override
  String get last30Days => '30 يوماً';

  @override
  String get noReportData => 'لا توجد جرعات في هذه الفترة.';

  @override
  String get openAlerts => 'فتح التنبيهات';
}
