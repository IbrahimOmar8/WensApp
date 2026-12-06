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
}
